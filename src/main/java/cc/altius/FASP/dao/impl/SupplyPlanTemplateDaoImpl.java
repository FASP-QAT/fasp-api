/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package cc.altius.FASP.dao.impl;

import cc.altius.FASP.dao.LabelDao;
import cc.altius.FASP.dao.RealmCountryDao;
import cc.altius.FASP.dao.SupplyPlanTemplateDao;
import cc.altius.FASP.model.CustomUserDetails;
import cc.altius.FASP.model.DTO.TemplateToProgramBudgetDTO;
import cc.altius.FASP.model.DTO.TemplateToProgramDTO;
import cc.altius.FASP.model.DTO.TemplateToProgramFundingSourceDTO;
import cc.altius.FASP.model.DTO.TemplateToProgramPlanningUnitDTO;
import cc.altius.FASP.model.DTO.TemplateToProgramProcurementAgentDTO;
import cc.altius.FASP.model.DTO.TemplateToProgramRealmCountryPlanningUnitDTO;
import cc.altius.FASP.model.DTO.TemplateToProgramRegionDTO;
import cc.altius.FASP.model.LabelConstants;
import cc.altius.FASP.model.RealmCountryPlanningUnit;
import cc.altius.FASP.utils.LogUtils;
import cc.altius.utils.DateUtils;
import java.util.Arrays;
import java.util.Date;
import java.util.HashMap;
import java.util.LinkedList;
import java.util.List;
import java.util.Map;
import javax.sql.DataSource;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.jdbc.core.namedparam.SqlParameterSource;
import org.springframework.jdbc.core.simple.SimpleJdbcInsert;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

/**
 *
 * @author akil
 */
@Repository
public class SupplyPlanTemplateDaoImpl implements SupplyPlanTemplateDao {

    @Autowired
    private LabelDao labelDao;
    @Autowired
    private RealmCountryDao reamlCountryDao;
    private NamedParameterJdbcTemplate namedParameterJdbcTemplate;
    private DataSource dataSource;
    private JdbcTemplate jdbcTemplate;

    @Autowired
    public void setDataSource(DataSource dataSource) {
        this.dataSource = dataSource;
        this.jdbcTemplate = new JdbcTemplate(dataSource);
        this.namedParameterJdbcTemplate = new NamedParameterJdbcTemplate(dataSource);
    }
    private final Logger logger = LoggerFactory.getLogger(this.getClass());

    @Override
    public int cloneProgramFromSupplyPlanTemplate(TemplateToProgramDTO programDetails, CustomUserDetails curUser) {
        return 1;
    }

    @Override
    @Transactional
    public int cloneAllOtherSupplyPlanDataFromTemplateToProgram(TemplateToProgramDTO programDetails, int programId, CustomUserDetails curUser) {
        Date curDate = DateUtils.getCurrentDateObject(DateUtils.EST);
        int rowsUpdated = 0;
        int result[] = null;
        String sqlString = "SET SESSION group_concat_max_len = 1000000";
        this.jdbcTemplate.update(sqlString);

        // PlanningUnits
        SimpleJdbcInsert si = new SimpleJdbcInsert(jdbcTemplate).withTableName("tmp_program_template_planning_unit");
        List<SqlParameterSource> paramList = new LinkedList<>();
        for (TemplateToProgramPlanningUnitDTO pu : programDetails.getPlanningUnitList()) {
            MapSqlParameterSource paramMap = new MapSqlParameterSource();
            paramMap.addValue("PROGRAM_TEMPLATE_ID", programDetails.getProgramTemplateId());
            paramMap.addValue("PROGRAM_ID", programId);
            paramMap.addValue("OLD_PLANNING_UNIT_ID", pu.getOldPlanningUnitId());
            paramMap.addValue("NEW_PLANNING_UNIT_ID", pu.getNewPlanningUnitId());
            paramList.add(paramMap);
        }
        logger.info(LogUtils.buildStringForLog("Batch insert into tmp_program_template_planning_unit", paramList.toArray(MapSqlParameterSource[]::new)));
        result = si.executeBatch(paramList.toArray(MapSqlParameterSource[]::new));
        logger.info("Rows updated = " + Arrays.toString(result));

        sqlString = "INSERT INTO rm_program_planning_unit "
                + "SELECT "
                + "    null, tpu.PROGRAM_ID, tpu.NEW_PLANNING_UNIT_ID, ppu.REORDER_FREQUENCY_IN_MONTHS, ppu.MIN_MONTHS_OF_STOCK, "
                + "    ppu.LOCAL_PROCUREMENT_LEAD_TIME, ppu.SHELF_LIFE, ppu.CATALOG_PRICE, ppu.MONTHS_IN_FUTURE_FOR_AMC, "
                + "    ppu.MONTHS_IN_PAST_FOR_AMC, ppu.PLAN_BASED_ON, ppu.MIN_QTY, ppu.DISTRIBUTION_LEAD_TIME, ppu.FORECAST_ERROR_THRESHOLD, "
                + "    ppu.NOTES, ppu.ACTIVE, :curUser, :curDate, :curUser, :curDate "
                + "FROM tmp_program_template_planning_unit tpu "
                + "LEFT JOIN rm_program_planning_unit ppu ON tpu.PROGRAM_TEMPLATE_ID=ppu.PROGRAM_ID AND tpu.OLD_PLANNING_UNIT_ID=ppu.PLANNING_UNIT_ID "
                + "WHERE tpu.PROGRAM_TEMPLATE_ID=:programTemplateId AND tpu.PROGRAM_ID=:programId";
        Map<String, Object> params = new HashMap<>();
        params.put("programId", programId);
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("curUser", curUser.getUserId());
        params.put("curDate", curDate);
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("Rows updated = " + rowsUpdated);
        si = null;
        paramList.clear();
        params.clear();

        // FundingSources translations
        si = new SimpleJdbcInsert(jdbcTemplate).withTableName("tmp_program_template_funding_source");
        for (TemplateToProgramFundingSourceDTO fs : programDetails.getFundingSourceList()) {
            MapSqlParameterSource paramMap = new MapSqlParameterSource();
            paramMap.addValue("PROGRAM_TEMPLATE_ID", programDetails.getProgramTemplateId());
            paramMap.addValue("PROGRAM_ID", programId);
            paramMap.addValue("OLD_FUNDING_SOURCE_ID", fs.getOldFundingSourceId());
            paramMap.addValue("NEW_FUNDING_SOURCE_ID", fs.getNewFundingSourceId());
            paramList.add(paramMap);
        }
        logger.info(LogUtils.buildStringForLog("Batch insert into tmp_program_template_funding_source", paramList.toArray(MapSqlParameterSource[]::new)));
        result = si.executeBatch(paramList.toArray(MapSqlParameterSource[]::new));
        logger.info("Rows updated = " + Arrays.toString(result));
        si = null;
        paramList.clear();
        params.clear();

        // ProcurementAgents translations
        si = new SimpleJdbcInsert(jdbcTemplate).withTableName("tmp_program_template_procurement_agent");
        for (TemplateToProgramProcurementAgentDTO pa : programDetails.getProcurementAgentList()) {
            MapSqlParameterSource paramMap = new MapSqlParameterSource();
            paramMap.addValue("PROGRAM_TEMPLATE_ID", programDetails.getProgramTemplateId());
            paramMap.addValue("PROGRAM_ID", programId);
            paramMap.addValue("OLD_PROCUREMENT_AGENT_ID", pa.getOldProcurementAgentId());
            paramMap.addValue("NEW_PROCUREMENT_AGENT_ID", pa.getNewProcurementAgentId());
            paramList.add(paramMap);
        }
        logger.info(LogUtils.buildStringForLog("Batch insert into tmp_program_template_procurement_agent", paramList.toArray(MapSqlParameterSource[]::new)));
        result = si.executeBatch(paramList.toArray(MapSqlParameterSource[]::new));
        logger.info("Rows updated = " + Arrays.toString(result));
        si = null;
        paramList.clear();
        params.clear();

        // Region translations
        si = new SimpleJdbcInsert(jdbcTemplate).withTableName("tmp_program_template_region");
        for (TemplateToProgramRegionDTO r : programDetails.getRegionList()) {
            MapSqlParameterSource paramMap = new MapSqlParameterSource();
            paramMap.addValue("PROGRAM_TEMPLATE_ID", programDetails.getProgramTemplateId());
            paramMap.addValue("PROGRAM_ID", programId);
            paramMap.addValue("OLD_REGION_ID", r.getOldRegionId());
            paramMap.addValue("NEW_REGION_ID", r.getNewRegionId());
            paramList.add(paramMap);
        }
        logger.info(LogUtils.buildStringForLog("Batch insert into tmp_program_template_region", paramList.toArray(MapSqlParameterSource[]::new)));
        result = si.executeBatch(paramList.toArray(MapSqlParameterSource[]::new));
        logger.info("Rows updated = " + Arrays.toString(result));
        si = null;
        paramList.clear();
        params.clear();

        // ProgramPlanningUnitsProcurementAgent
        sqlString = "INSERT INTO rm_program_planning_unit_procurement_agent "
                + "SELECT "
                + "    null, tpa.PROGRAM_ID, tpu.NEW_PLANNING_UNIT_ID, tpa.NEW_PROCUREMENT_AGENT_ID, ppupa.PRICE, "
                + "    ppupa.SEA_FREIGHT_PERC, ppupa.AIR_FREIGHT_PERC, ppupa.ROAD_FREIGHT_PERC, ppupa.PLANNED_TO_SUBMITTED_LEAD_TIME, ppupa.SUBMITTED_TO_APPROVED_LEAD_TIME, "
                + "    ppupa.APPROVED_TO_SHIPPED_LEAD_TIME, ppupa.SHIPPED_TO_ARRIVED_BY_AIR_LEAD_TIME, ppupa.SHIPPED_TO_ARRIVED_BY_SEA_LEAD_TIME, ppupa.SHIPPED_TO_ARRIVED_BY_ROAD_LEAD_TIME, ppupa.ARRIVED_TO_DELIVERED_LEAD_TIME, "
                + "    ppupa.LOCAL_PROCUREMENT_LEAD_TIME, ppupa.ACTIVE, :curUser, :curDate, :curUser, :curDate "
                + "FROM tmp_program_template_planning_unit tpu "
                + "LEFT JOIN rm_program_planning_unit_procurement_agent ppupa ON tpu.PROGRAM_TEMPLATE_ID=ppupa.PROGRAM_ID AND tpu.OLD_PLANNING_UNIT_ID=ppupa.PLANNING_UNIT_ID AND tpu.PROGRAM_ID=:programId "
                + "LEFT JOIN tmp_program_template_procurement_agent tpa ON tpu.PROGRAM_ID=tpa.PROGRAM_ID AND ppupa.PROCUREMENT_AGENT_ID=tpa.OLD_PROCUREMENT_AGENT_ID AND tpa.PROGRAM_ID=:programId "
                + "WHERE tpu.PROGRAM_ID=:programId AND tpu.NEW_PLANNING_UNIT_ID is not null";
        params.put("programId", programId);
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("curUser", curUser.getUserId());
        params.put("curDate", curDate);
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("Rows updated = " + rowsUpdated);
        params.clear();

        // RealmCountryPlanningUnits
        si = new SimpleJdbcInsert(jdbcTemplate).withTableName("tmp_program_template_realm_country_planning_unit");
        for (TemplateToProgramRealmCountryPlanningUnitDTO rcpu : programDetails.getRealmCountryPlanningUnitList()) {
            MapSqlParameterSource paramMap = new MapSqlParameterSource();
            paramMap.addValue("PROGRAM_TEMPLATE_ID", programDetails.getProgramTemplateId());
            paramMap.addValue("PROGRAM_ID", programId);
            paramMap.addValue("OLD_PLANNING_UNIT_ID", rcpu.getOldPlanningUnitId());
            paramMap.addValue("OLD_RCPU_ID", rcpu.getOldRcpuId());
            if (rcpu.getNewRcpuId() == null) {
                // Create a new RCPU based on the Old one
                RealmCountryPlanningUnit rcpuCurrent = this.reamlCountryDao.getRealmCountryPlanningUnitById(rcpu.getOldRcpuId(), curUser);
                int labelId = this.labelDao.addLabel(rcpuCurrent.getLabel(), LabelConstants.RM_REALM_COUNTRY_PLANNING_UNIT, curUser.getUserId());
                TemplateToProgramPlanningUnitDTO oldPu = programDetails.getPlanningUnitList().stream()
                        .filter(dto -> dto.getOldPlanningUnitId() == rcpu.getOldPlanningUnitId())
                        .findFirst()
                        .orElse(null);

                if (oldPu == null) {
                    throw new RuntimeException("Could not find the PU mentioned in RCPU list " + rcpu.getOldPlanningUnitId());
                }
                params.clear();
                params.put("PLANNING_UNIT_ID", oldPu.getNewPlanningUnitId());
                params.put("REALM_COUNTRY_ID", programDetails.getRealmCountry().getRealmCountryId());
                params.put("LABEL_ID", labelId);
                params.put("SKU_CODE", programId + "-" + rcpuCurrent.getSkuCode());
                params.put("UNIT_ID", rcpuCurrent.getUnit().getUnitId());
                params.put("CONVERSION_METHOD", rcpuCurrent.getConversionMethod());
                params.put("CONVERSION_NUMBER", rcpuCurrent.getConversionNumber());
                params.put("GTIN", null);
                params.put("ACTIVE", true);
                params.put("CREATED_BY", curUser.getUserId());
                params.put("CREATED_DATE", curDate);
                params.put("LAST_MODIFIED_BY", curUser.getUserId());
                params.put("LAST_MODIFIED_DATE", curDate);
                logger.info(LogUtils.buildStringForLog("Insert into rm_realm_country_planning_unit", paramList.toArray(MapSqlParameterSource[]::new)));
                SimpleJdbcInsert rcpuInsert = new SimpleJdbcInsert(jdbcTemplate).withTableName("rm_realm_country_planning_unit").usingGeneratedKeyColumns("REALM_COUNTRY_PLANNING_UNIT_ID");
                int newRcpuId = rcpuInsert.executeAndReturnKey(params).intValue();
                logger.info("New RCPU created = " + newRcpuId);
                rcpu.setNewRcpuId(newRcpuId);
            }
            paramMap.addValue("NEW_RCPU_ID", rcpu.getNewRcpuId());
            paramList.add(paramMap);
        }
        logger.info(LogUtils.buildStringForLog("Batch insert into tmp_program_realm_country_planning_unit", paramList.toArray(MapSqlParameterSource[]::new)));
        result = si.executeBatch(paramList.toArray(MapSqlParameterSource[]::new));
        logger.info("Rows updated = " + Arrays.toString(result));
        si = null;
        paramList.clear();
        params.clear();

        // Batches
        sqlString = "SELECT group_concat(DISTINCT b2.BATCH_ID) as USED_BATCH_IDS "
                + "    FROM ( "
                + "         SELECT ctbi.BATCH_ID "
                + "         FROM rm_consumption c  "
                + "         LEFT JOIN rm_consumption_trans ct ON c.CONSUMPTION_ID=ct.CONSUMPTION_ID "
                + "         LEFT JOIN rm_consumption_trans_batch_info ctbi ON ct.CONSUMPTION_TRANS_ID=ctbi.CONSUMPTION_TRANS_ID "
                + "         LEFT JOIN tmp_program_template_planning_unit tpu ON c.PROGRAM_ID=tpu.PROGRAM_TEMPLATE_ID AND tpu.PROGRAM_ID=:programId AND tpu.OLD_PLANNING_UNIT_ID=ct.PLANNING_UNIT_ID "
                + "         WHERE c.PROGRAM_ID=:programTemplateId AND tpu.NEW_PLANNING_UNIT_ID IS NOT NULL AND ctbi.BATCH_ID is not null "
                + "         UNION "
                + "         SELECT ctbi.BATCH_ID "
                + "         FROM rm_inventory c  "
                + "         LEFT JOIN rm_inventory_trans ct ON c.INVENTORY_ID=ct.INVENTORY_ID "
                + "         LEFT JOIN rm_inventory_trans_batch_info ctbi ON ct.INVENTORY_TRANS_ID=ctbi.INVENTORY_TRANS_ID "
                + "         LEFT JOIN rm_realm_country_planning_unit rcpu ON ct.REALM_COUNTRY_PLANNING_UNIT_ID=rcpu.REALM_COUNTRY_PLANNING_UNIT_ID "
                + "         LEFT JOIN tmp_program_template_planning_unit tpu ON c.PROGRAM_ID=tpu.PROGRAM_TEMPLATE_ID AND tpu.PROGRAM_ID=:programId AND tpu.OLD_PLANNING_UNIT_ID=rcpu.PLANNING_UNIT_ID "
                + "         WHERE c.PROGRAM_ID=:programTemplateId AND tpu.NEW_PLANNING_UNIT_ID IS NOT NULL and ctbi.BATCH_ID is not null "
                + "         UNION "
                + "         SELECT ctbi.BATCH_ID "
                + "         FROM rm_shipment c  "
                + "         LEFT JOIN rm_shipment_trans ct ON c.SHIPMENT_ID=ct.SHIPMENT_ID "
                + "         LEFT JOIN rm_shipment_trans_batch_info ctbi ON ct.SHIPMENT_TRANS_ID=ctbi.SHIPMENT_TRANS_ID "
                + "         LEFT JOIN tmp_program_template_planning_unit tpu ON c.PROGRAM_ID=tpu.PROGRAM_TEMPLATE_ID AND tpu.PROGRAM_ID=:programId AND tpu.OLD_PLANNING_UNIT_ID=ct.PLANNING_UNIT_ID "
                + "         WHERE c.PROGRAM_ID=:programTemplateId AND tpu.NEW_PLANNING_UNIT_ID IS NOT NULL and ctbi.BATCH_ID is not null "
                + "         UNION "
                + "         SELECT bt.BATCH_ID "
                + "         FROM rm_batch_inventory bi "
                + "         LEFT JOIN rm_batch_inventory_trans bt ON bi.BATCH_INVENTORY_ID=bt.BATCH_INVENTORY_ID "
                + "         LEFT JOIN tmp_program_template_planning_unit tpu ON bi.PROGRAM_ID=tpu.PROGRAM_TEMPLATE_ID AND tpu.PROGRAM_ID=:programId AND bi.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "         WHERE bi.PROGRAM_ID=:programTemplateId AND tpu.NEW_PLANNING_UNIT_ID is not null and bt.BATCH_ID is not null "
                + "         UNION "
                + "         SELECT spbq.BATCH_ID "
                + "         FROM rm_supply_plan_batch_qty spbq "
                + "         LEFT JOIN tmp_program_template_planning_unit tpu ON spbq.PROGRAM_ID=tpu.PROGRAM_TEMPLATE_ID AND tpu.PROGRAM_ID=:programId AND spbq.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "         WHERE spbq.PROGRAM_ID=:programTemplateId and spbq.VERSION_ID=1 and tpu.NEW_PLANNING_UNIT_ID IS NOT NULL AND spbq.BATCH_ID is not null "
                + "     ) as b2  "
                + "WHERE b2.BATCH_ID IS NOT NULL";
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        String usedBatchIds = this.namedParameterJdbcTemplate.queryForObject(sqlString, params, String.class);
        logger.info("usedBatchIds = " + usedBatchIds);
        sqlString = "INSERT INTO rm_batch_info "
                + "SELECT null, tpu.PROGRAM_ID, tpu.NEW_PLANNING_UNIT_ID, "
                + "     IF( "
                + "         b.AUTO_GENERATED, "
                + "         CONCAT( "
                + "             'QAT', "
                + "             LPAD(tpu.PROGRAM_ID, 6,'0'), "
                + "             LPAD(tpu.NEW_PLANNING_UNIT_ID, 8,'0'), "
                + "             date_format(CONCAT(LEFT(ADDDATE(:curDate, INTERVAL ppu.SHELF_LIFE MONTH),7),'-01'), '%y%m%d'), "
                + "             SUBSTRING('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', RAND()*36+1, 1), "
                + "             SUBSTRING('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', RAND()*36+1, 1), "
                + "             SUBSTRING('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', RAND()*36+1, 1) "
                + "         ), "
                + "         b.BATCH_NO), "
                + "         DATE_ADD(b.EXPIRY_DATE, INTERVAL :offsetMonths MONTH), :curDate, b.BATCH_ID, b.AUTO_GENERATED "
                + "FROM rm_batch_info b "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON b.PROGRAM_ID=tpu.PROGRAM_TEMPLATE_ID AND tpu.PROGRAM_ID=:programId AND b.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "LEFT JOIN rm_program_planning_unit ppu ON ppu.PROGRAM_ID=b.PROGRAM_ID AND ppu.PLANNING_UNIT_ID=b.PLANNING_UNIT_ID "
                + "WHERE b.PROGRAM_ID=:programTemplateId AND tpu.NEW_PLANNING_UNIT_ID is not null AND FIND_IN_SET(b.BATCH_ID, :usedBatchIds)";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("usedBatchIds", usedBatchIds);
        params.put("offsetMonths", programDetails.getOffsetMonths());
        params.put("curDate", curDate);
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        // Budgets
        // Budget translations
        si = new SimpleJdbcInsert(jdbcTemplate).withTableName("tmp_program_template_budget");
        for (TemplateToProgramBudgetDTO b : programDetails.getBudgetList()) {
            MapSqlParameterSource paramMap = new MapSqlParameterSource();
            paramMap.addValue("PROGRAM_TEMPLATE_ID", programDetails.getProgramTemplateId());
            paramMap.addValue("PROGRAM_ID", programId);
            paramMap.addValue("OLD_BUDGET_ID", b.getOldBudgetId());
            paramMap.addValue("NEW_BUDGET_ID", b.getNewBudgetId());
            paramMap.addValue("NEW_BUDGET_CODE", b.getNewBudgetCode());
            paramMap.addValue("NEW_BUDGET_NAME", b.getNewBudgetName());
            paramList.add(paramMap);
        }
        logger.info(LogUtils.buildStringForLog("Batch insert into tmp_program_template_budget", paramList.toArray(MapSqlParameterSource[]::new)));
        result = si.executeBatch(paramList.toArray(MapSqlParameterSource[]::new));
        logger.info("Rows updated = " + Arrays.toString(result));
        si = null;
        paramList.clear();
        params.clear();
        
        // Now create the Budgets or do the mapping
        sqlString = "CALL create_budgets_for_program(:programId, :programTemplateId, :curUser, :curDate, :offsetMonths)";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("offsetMonths", programDetails.getOffsetMonths());
        params.put("curDate", curDate);
        params.put("curUser", curUser.getUserId());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        this.namedParameterJdbcTemplate.update(sqlString, params);

        // Consumption
        sqlString = "INSERT INTO rm_consumption "
                + "SELECT null, tpu.PROGRAM_ID, :curUser, :curDate, :curUser, :curDate, 1, CONCAT(c.CONSUMPTION_ID,'~',MAX(ct.VERSION_ID)) "
                + "FROM rm_consumption c "
                + "LEFT JOIN rm_consumption_trans ct ON c.CONSUMPTION_ID=ct.CONSUMPTION_ID "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON tpu.PROGRAM_TEMPLATE_ID=c.PROGRAM_ID AND tpu.PROGRAM_ID=:programId AND ct.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "WHERE "
                + "     ct.VERSION_ID<=1 "
                + "     AND c.PROGRAM_ID=:programTemplateId "
                + "     AND tpu.NEW_PLANNING_UNIT_ID IS NOT NULL "
                + "GROUP BY ct.CONSUMPTION_ID";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("curDate", curDate);
        params.put("curUser", curUser.getUserId());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        sqlString = "INSERT INTO rm_consumption_trans "
                + "SELECT "
                + "     null, c.CONSUMPTION_ID, tr.NEW_REGION_ID, tpu.NEW_PLANNING_UNIT_ID, DATE_ADD(ct.CONSUMPTION_DATE, INTERVAL :offsetMonths MONTH), "
                + "     trcpu.NEW_RCPU_ID, ct.ACTUAL_FLAG, ct.CONSUMPTION_QTY, ct.CONSUMPTION_RCPU_QTY, ct.DAYS_OF_STOCK_OUT, "
                + "     ct.DATA_SOURCE_ID, ct.NOTES, ct.ACTIVE, :curUser, :curDate, "
                + "     c.MAX_VERSION_ID "
                + "FROM rm_consumption c "
                + "LEFT JOIN rm_consumption_trans ct ON ct.CONSUMPTION_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND ct.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1) "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON tpu.PROGRAM_ID=c.PROGRAM_ID AND ct.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "LEFT JOIN tmp_program_template_realm_country_planning_unit trcpu ON trcpu.PROGRAM_ID=c.PROGRAM_ID AND ct.REALM_COUNTRY_PLANNING_UNIT_ID=trcpu.OLD_RCPU_ID "
                + "LEFT JOIN tmp_program_template_region tr ON tr.PROGRAM_ID=c.PROGRAM_ID AND tr.OLD_REGION_ID=ct.REGION_ID "
                + "WHERE c.PROGRAM_ID=:programId";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("offsetMonths", programDetails.getOffsetMonths());
        params.put("curDate", curDate);
        params.put("curUser", curUser.getUserId());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        sqlString = "INSERT INTO rm_consumption_trans_batch_info "
                + "SELECT null, ct.CONSUMPTION_TRANS_ID, bi.BATCH_ID, ctbi.CONSUMPTION_QTY "
                + "FROM rm_consumption c "
                + "LEFT JOIN rm_consumption_trans cto ON cto.CONSUMPTION_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND cto.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1) "
                + "LEFT JOIN rm_consumption_trans ct ON ct.CONSUMPTION_ID=c.CONSUMPTION_ID "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON tpu.PROGRAM_ID=c.PROGRAM_ID AND cto.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "LEFT JOIN rm_consumption_trans_batch_info ctbi ON cto.CONSUMPTION_TRANS_ID=ctbi.CONSUMPTION_TRANS_ID "
                + "LEFT JOIN rm_batch_info bi ON bi.PROGRAM_ID=c.PROGRAM_ID AND bi.PLANNING_UNIT_ID=ct.PLANNING_UNIT_ID AND bi.TMP_ID=ctbi.BATCH_ID "
                + "WHERE c.PROGRAM_ID=:programId "
                + "AND ctbi.CONSUMPTION_TRANS_BATCH_INFO_ID is not null "
                + "AND tpu.NEW_PLANNING_UNIT_ID is not null";
        params.clear();
        params.put("programId", programId);
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        // Inventory
        sqlString = "INSERT INTO rm_inventory "
                + "SELECT null, trcpu.PROGRAM_ID, :curUser, :curDate, :curUser, :curDate, 1, CONCAT(i.INVENTORY_ID,'~',MAX(it.VERSION_ID)) "
                + "FROM rm_inventory i "
                + "LEFT JOIN rm_inventory_trans it ON i.INVENTORY_ID=it.INVENTORY_ID  "
                + "LEFT JOIN tmp_program_template_realm_country_planning_unit trcpu ON trcpu.PROGRAM_TEMPLATE_ID=i.PROGRAM_ID AND trcpu.PROGRAM_ID=:programId AND it.REALM_COUNTRY_PLANNING_UNIT_ID=trcpu.OLD_RCPU_ID "
                + "WHERE  "
                + "     it.VERSION_ID<=1 "
                + "	AND i.PROGRAM_ID=:programTemplateId "
                + "     AND trcpu.NEW_RCPU_ID IS NOT NULL "
                + "GROUP BY it.INVENTORY_ID";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("curDate", curDate);
        params.put("curUser", curUser.getUserId());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        sqlString = "INSERT INTO rm_inventory_trans "
                + "SELECT "
                + "	null, i.INVENTORY_ID, DATE_ADD(it.INVENTORY_DATE, INTERVAL :offsetMonths MONTH), tr.NEW_REGION_ID, trcpu.NEW_RCPU_ID,  "
                + "    it.ACTUAL_QTY, it.ADJUSTMENT_QTY, it.DATA_SOURCE_ID, it.NOTES, it.ACTIVE,  "
                + "    it.ADD_NEW_BATCH, :curUser, :curDate, i.MAX_VERSION_ID "
                + "FROM rm_inventory i  "
                + "LEFT JOIN rm_inventory_trans it ON it.INVENTORY_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND it.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1) "
                + "LEFT JOIN tmp_program_template_realm_country_planning_unit trcpu ON trcpu.PROGRAM_ID=i.PROGRAM_ID AND it.REALM_COUNTRY_PLANNING_UNIT_ID=trcpu.OLD_RCPU_ID "
                + "LEFT JOIN tmp_program_template_region tr ON tr.PROGRAM_ID=i.PROGRAM_ID AND tr.OLD_REGION_ID=it.REGION_ID "
                + "WHERE i.PROGRAM_ID=@programId";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("offsetMonths", programDetails.getOffsetMonths());
        params.put("curDate", curDate);
        params.put("curUser", curUser.getUserId());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        sqlString = "INSERT INTO rm_inventory_trans_batch_info "
                + "SELECT null, it.INVENTORY_TRANS_ID, bi.BATCH_ID, itbi.ACTUAL_QTY, itbi.ADJUSTMENT_QTY "
                + "FROM rm_inventory i  "
                + "LEFT JOIN rm_inventory_trans ito ON ito.INVENTORY_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND ito.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1) "
                + "LEFT JOIN rm_inventory_trans it ON it.INVENTORY_ID=i.INVENTORY_ID "
                + "LEFT JOIN tmp_program_template_realm_country_planning_unit trcpu ON trcpu.PROGRAM_ID=i.PROGRAM_ID AND trcpu.NEW_RCPU_ID=it.REALM_COUNTRY_PLANNING_UNIT_ID "
                + "LEFT JOIN rm_inventory_trans_batch_info itbi ON ito.INVENTORY_TRANS_ID=itbi.INVENTORY_TRANS_ID "
                + "LEFT JOIN rm_batch_info bi ON bi.PROGRAM_ID=i.PROGRAM_ID AND bi.TMP_ID=itbi.BATCH_ID "
                + "WHERE i.PROGRAM_ID=:programId  "
                + "AND itbi.INVENTORY_TRANS_BATCH_INFO_ID is not null "
                + "AND trcpu.NEW_RCPU_ID is not null";
        params.clear();
        params.put("programId", programId);
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        // Batch Inventory
        sqlString = "INSERT INTO rm_batch_inventory "
                + "SELECT null, tpu.PROGRAM_ID, tpu.NEW_PLANNING_UNIT_ID, DATE_ADD(bi.INVENTORY_DATE, INTERVAL :offsetMonths MONTH), 1, :curDate, :curUser, :curDate, :curUser, CONCAT(bi.BATCH_INVENTORY_ID,'~',MAX(bt.VERSION_ID)) "
                + "FROM rm_batch_inventory bi "
                + "LEFT JOIN rm_batch_inventory_trans bt ON bi.BATCH_INVENTORY_ID=bt.BATCH_INVENTORY_ID "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON tpu.PROGRAM_TEMPLATE_ID=bi.PROGRAM_ID AND tpu.PROGRAM_ID=:programId AND bi.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "WHERE "
                + "     bt.VERSION_ID<=1 "
                + "     AND bi.PROGRAM_ID=:programTemplateId "
                + "     AND tpu.NEW_PLANNING_UNIT_ID IS NOT NULL "
                + "GROUP BY bt.BATCH_INVENTORY_ID";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("offsetMonths", programDetails.getOffsetMonths());
        params.put("curDate", curDate);
        params.put("curUser", curUser.getUserId());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        sqlString = "INSERT INTO rm_batch_inventory_trans "
                + "SELECT "
                + "     null, b.BATCH_INVENTORY_ID, bi.BATCH_ID, bt.QTY,  "
                + "     :curUser, :curDate, bt.ACTIVE, 1 "
                + "FROM rm_batch_inventory b "
                + "LEFT JOIN rm_batch_inventory_trans bt ON bt.BATCH_INVENTORY_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND bt.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1) "
                + "LEFT JOIN rm_batch_info bi ON bi.PROGRAM_ID=b.PROGRAM_ID AND bi.PLANNING_UNIT_ID=b.PLANNING_UNIT_ID AND bi.TMP_ID=bt.BATCH_ID "
                + "WHERE b.PROGRAM_ID=:programId";
        params.clear();
        params.put("programId", programId);
        params.put("curDate", curDate);
        params.put("curUser", curUser.getUserId());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        // Shipment
        sqlString = "INSERT INTO rm_shipment "
                + "SELECT null, tpu.PROGRAM_ID, s.SUGGESTED_QTY, s.CURRENCY_ID, s.CONVERSION_RATE_TO_USD, s.PARENT_SHIPMENT_ID, :curUser, :curDate, :curUser, :curDate, 1, CONCAT(s.SHIPMENT_ID,'~',MAX(st.VERSION_ID)) "
                + "FROM rm_shipment s "
                + "LEFT JOIN rm_shipment_trans st ON s.SHIPMENT_ID=st.SHIPMENT_ID "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON tpu.PROGRAM_TEMPLATE_ID=s.PROGRAM_ID AND tpu.PROGRAM_ID=:programId AND st.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "WHERE "
                + "     st.VERSION_ID<=1 "
                + "     AND s.PROGRAM_ID=:programTemplateId "
                + "     AND tpu.NEW_PLANNING_UNIT_ID IS NOT NULL "
                + "GROUP BY st.SHIPMENT_ID";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("curDate", curDate);
        params.put("curUser", curUser.getUserId());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        sqlString = "INSERT INTO rm_shipment_trans "
                + "SELECT "
                + "     null, s.SHIPMENT_ID, tpu.NEW_PLANNING_UNIT_ID, trcpu.NEW_RCPU_ID, tpa.NEW_PROCUREMENT_AGENT_ID, "
                + "     tfs.NEW_FUNDING_SOURCE_ID, tb.NEW_BUDGET_ID, "
                + "     DATE_ADD(st.EXPECTED_DELIVERY_DATE, INTERVAL :offsetMonths MONTH), "
                + "     st.PROCUREMENT_UNIT_ID, st.SUPPLIER_ID, "
                + "     st.SHIPMENT_QTY, st.SHIPMENT_RCPU_QTY, st.RATE, st.PRODUCT_COST, st.SHIPMENT_MODE, "
                + "     st.FREIGHT_COST, "
                + "     DATE_ADD(st.PLANNED_DATE, INTERVAL :offsetMonths MONTH), "
                + "     DATE_ADD(st.SUBMITTED_DATE, INTERVAL :offsetMonths MONTH), "
                + "     DATE_ADD(st.APPROVED_DATE, INTERVAL :offsetMonths MONTH), "
                + "     DATE_ADD(st.SHIPPED_DATE, INTERVAL :offsetMonths MONTH),  "
                + "     DATE_ADD(st.ARRIVED_DATE, INTERVAL :offsetMonths MONTH), "
                + "     DATE_ADD(st.RECEIVED_DATE, INTERVAL :offsetMonths MONTH), "
                + "     st.SHIPMENT_STATUS_ID, st.NOTES, 0, st.ORDER_NO, st.PRIME_LINE_NO, st.ACCOUNT_FLAG, st.EMERGENCY_ORDER, st.LOCAL_PROCUREMENT, "
                + "     :curUser, st.DATA_SOURCE_ID, :curDate, s.MAX_VERSION_ID, st.ACTIVE, "
                + "    null, st.AUTO_GENERATED_FREIGHT "
                + "FROM rm_shipment s "
                + "LEFT JOIN rm_shipment_trans st ON st.SHIPMENT_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND st.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1) "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON tpu.PROGRAM_ID=s.PROGRAM_ID AND st.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "LEFT JOIN tmp_program_template_realm_country_planning_unit trcpu ON trcpu.PROGRAM_ID=s.PROGRAM_ID AND st.REALM_COUNTRY_PLANNING_UNIT_ID=trcpu.OLD_RCPU_ID "
                + "LEFT JOIN tmp_program_template_procurement_agent tpa ON tpa.PROGRAM_ID=s.PROGRAM_ID AND tpa.OLD_PROCUREMENT_AGENT_ID=st.PROCUREMENT_AGENT_ID "
                + "LEFT JOIN tmp_program_template_funding_source tfs ON tfs.PROGRAM_ID=s.PROGRAM_ID AND tfs.OLD_FUNDING_SOURCE_ID=st.FUNDING_SOURCE_ID "
                + "LEFT JOIN tmp_program_template_budget tb ON tb.PROGRAM_ID=s.PROGRAM_ID AND tb.OLD_BUDGET_ID=st.BUDGET_ID "
                + "WHERE s.PROGRAM_ID=:programId";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("offsetMonths", programDetails.getOffsetMonths());
        params.put("curDate", curDate);
        params.put("curUser", curUser.getUserId());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        sqlString = "INSERT INTO rm_shipment_trans_batch_info "
                + "SELECT null, st.SHIPMENT_TRANS_ID, bi.BATCH_ID, stbi.BATCH_SHIPMENT_QTY "
                + "FROM rm_shipment s "
                + "LEFT JOIN rm_shipment_trans sto ON sto.SHIPMENT_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND sto.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1) "
                + "LEFT JOIN rm_shipment_trans st ON st.SHIPMENT_ID=s.SHIPMENT_ID "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON tpu.PROGRAM_ID=s.PROGRAM_ID AND sto.PLANNING_UNIT_ID=tpu.OLD_PLANNING_UNIT_ID "
                + "LEFT JOIN rm_shipment_trans_batch_info stbi ON sto.SHIPMENT_TRANS_ID=stbi.SHIPMENT_TRANS_ID "
                + "LEFT JOIN rm_batch_info bi ON bi.PROGRAM_ID=s.PROGRAM_ID AND bi.PLANNING_UNIT_ID=st.PLANNING_UNIT_ID AND bi.TMP_ID=stbi.BATCH_ID "
                + "WHERE s.PROGRAM_ID=:programId "
                + "AND stbi.SHIPMENT_TRANS_BATCH_INFO_ID is not null "
                + "AND tpu.NEW_PLANNING_UNIT_ID is not null";
        params.clear();
        params.put("programId", programId);
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        // SupplyPlan
        sqlString = "INSERT INTO rm_supply_plan_amc "
                + "SELECT "
                + "     null, tpu.PROGRAM_ID, 1, tpu.NEW_PLANNING_UNIT_ID, DATE_ADD(spa.TRANS_DATE, INTERVAL :offsetMonths MONTH), "
                + "     spa.AMC, spa.AMC_COUNT, spa.MOS, spa.MOS_WPS, spa.MOS_WTBDPS, "
                + "     spa.MIN_STOCK_QTY, spa.MIN_STOCK_MOS, spa.MAX_STOCK_QTY, spa.MAX_STOCK_MOS, spa.OPENING_BALANCE, "
                + "     spa.OPENING_BALANCE_WPS, spa.OPENING_BALANCE_WTBDPS, spa.MANUAL_PLANNED_SHIPMENT_QTY, spa.MANUAL_PLANNED_SHIPMENT_WTBD_QTY, spa.MANUAL_SUBMITTED_SHIPMENT_QTY, "
                + "     spa.MANUAL_APPROVED_SHIPMENT_QTY, spa.MANUAL_SHIPPED_SHIPMENT_QTY, spa.MANUAL_RECEIVED_SHIPMENT_QTY, spa.MANUAL_ONHOLD_SHIPMENT_QTY, spa.ERP_PLANNED_SHIPMENT_QTY, "
                + "     spa.ERP_PLANNED_SHIPMENT_WTBD_QTY, spa.ERP_SUBMITTED_SHIPMENT_QTY, spa.ERP_APPROVED_SHIPMENT_QTY, spa.ERP_SHIPPED_SHIPMENT_QTY, spa.ERP_RECEIVED_SHIPMENT_QTY, "
                + "     spa.ERP_ONHOLD_SHIPMENT_QTY, spa.SHIPMENT_QTY, spa.FORECASTED_CONSUMPTION_QTY, spa.ACTUAL_CONSUMPTION_QTY, spa.ADJUSTED_CONSUMPTION_QTY, "
                + "     spa.ACTUAL, spa.ADJUSTMENT_MULTIPLIED_QTY, spa.STOCK_MULTIPLIED_QTY, spa.REGION_COUNT, spa.REGION_COUNT_FOR_STOCK, "
                + "     spa.EXPIRED_STOCK, spa.EXPIRED_STOCK_WPS, spa.EXPIRED_STOCK_WTBDPS, spa.CLOSING_BALANCE, spa.CLOSING_BALANCE_WPS, "
                + "     spa.CLOSING_BALANCE_WTBDPS, spa.UNMET_DEMAND, spa.UNMET_DEMAND_WPS, spa.UNMET_DEMAND_WTBDPS, spa.NATIONAL_ADJUSTMENT, "
                + "     spa.NATIONAL_ADJUSTMENT_WPS, spa.NATIONAL_ADJUSTMENT_WTBDPS "
                + "FROM rm_supply_plan_amc spa "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON spa.PROGRAM_ID=tpu.PROGRAM_TEMPLATE_ID AND tpu.PROGRAM_ID=:programId AND tpu.OLD_PLANNING_UNIT_ID=spa.PLANNING_UNIT_ID "
                + "WHERE "
                + "     spa.PROGRAM_ID=:programTemplateId AND spa.VERSION_ID=1 "
                + "     AND tpu.NEW_PLANNING_UNIT_ID IS NOT NULL";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("offsetMonths", programDetails.getOffsetMonths());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);

        // SupplyPlanBatchQty
        sqlString = "INSERT INTO rm_supply_plan_batch_qty "
                + "SELECT "
                + "     null, tpu.PROGRAM_ID, 1, tpu.NEW_PLANNING_UNIT_ID, DATE_ADD(spbq.TRANS_DATE, INTERVAL :offsetMonths MONTH), "
                + "     bi.BATCH_ID, DATE_ADD(spbq.EXPIRY_DATE, INTERVAL :offsetMonths MONTH), spbq.ACTUAL_CONSUMPTION_QTY, spbq.ACTUAL, spbq.SHIPMENT_QTY, "
                + "     spbq.SHIPMENT_QTY_WPS, spbq.SHIPMENT_QTY_WTBDPS, spbq.ADJUSTMENT_MULTIPLIED_QTY, spbq.STOCK_MULTIPLIED_QTY, "
                + "     spbq.ALL_REGIONS_REPORTED_STOCK, spbq.USE_ADJUSTMENT, spbq.OPENING_BALANCE, spbq.OPENING_BALANCE_WPS, spbq.OPENING_BALANCE_WTBDPS, "
                + "     spbq.EXPIRED_STOCK, spbq.EXPIRED_STOCK_WPS, spbq.EXPIRED_STOCK_WTBDPS, spbq.CALCULATED_CONSUMPTION, spbq.CALCULATED_CONSUMPTION_WPS, "
                + "     spbq.CALCULATED_CONSUMPTION_WTBDPS, spbq.CLOSING_BALANCE, spbq.CLOSING_BALANCE_WPS, spbq.CLOSING_BALANCE_WTBDPS "
                + "FROM rm_supply_plan_batch_qty spbq "
                + "LEFT JOIN tmp_program_template_planning_unit tpu ON spbq.PROGRAM_ID=tpu.PROGRAM_TEMPLATE_ID AND tpu.PROGRAM_ID=:programId AND tpu.OLD_PLANNING_UNIT_ID=spbq.PLANNING_UNIT_ID "
                + "LEFT JOIN rm_batch_info bi ON bi.PROGRAM_ID=tpu.PROGRAM_ID AND bi.PLANNING_UNIT_ID=tpu.NEW_PLANNING_UNIT_ID AND spbq.BATCH_ID=bi.TMP_ID "
                + "WHERE "
                + "     spbq.PROGRAM_ID=:programTemplateId AND spbq.VERSION_ID=1 "
                + "     AND tpu.NEW_PLANNING_UNIT_ID IS NOT NULL";
        params.clear();
        params.put("programTemplateId", programDetails.getProgramTemplateId());
        params.put("programId", programId);
        params.put("offsetMonths", programDetails.getOffsetMonths());
        logger.info(LogUtils.buildStringForLog(sqlString, params));
        rowsUpdated = this.namedParameterJdbcTemplate.update(sqlString, params);
        logger.info("rowsUpdated = " + rowsUpdated);
        
        return 1;
    }

}
