/* 
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Other/SQLTemplate.sql to edit this template
 */
/**
 * Author:  akil
 * Created: Dec 4, 2026
 */

USE `fasp`;
CREATE  OR REPLACE 
    ALGORITHM = UNDEFINED 
    DEFINER = `faspUser`@`localhost` 
    SQL SECURITY DEFINER
VIEW `vw_all_program` AS
    SELECT 
        `p`.`PROGRAM_ID` AS `PROGRAM_ID`,
        `p`.`PROGRAM_CODE` AS `PROGRAM_CODE`,
        `p`.`REALM_COUNTRY_ID` AS `REALM_COUNTRY_ID`,
        GROUP_CONCAT(DISTINCT `pha`.`HEALTH_AREA_ID`
            SEPARATOR ',') AS `HEALTH_AREA_ID`,
        GROUP_CONCAT(DISTINCT `pfs`.`FUNDING_SOURCE_ID`
            SEPARATOR ',') AS `FUNDING_SOURCE_ID`,
        GROUP_CONCAT(DISTINCT `ppa`.`PROCUREMENT_AGENT_ID`
            SEPARATOR ',') AS `PROCUREMENT_AGENT_ID`,
        `p`.`ORGANISATION_ID` AS `ORGANISATION_ID`,
        `p`.`LABEL_ID` AS `LABEL_ID`,
        `pl`.`LABEL_EN` AS `LABEL_EN`,
        `pl`.`LABEL_FR` AS `LABEL_FR`,
        `pl`.`LABEL_SP` AS `LABEL_SP`,
        `pl`.`LABEL_PR` AS `LABEL_PR`,
        `p`.`PROGRAM_TYPE_ID` AS `PROGRAM_TYPE_ID`,
        `p`.`CREATED_BY` AS `CREATED_BY`,
        `p`.`CREATED_DATE` AS `CREATED_DATE`,
        `p`.`LAST_MODIFIED_BY` AS `LAST_MODIFIED_BY`,
        `p`.`LAST_MODIFIED_DATE` AS `LAST_MODIFIED_DATE`,
        `p`.`ACTIVE` AS `ACTIVE`,
        `p`.`CURRENT_VERSION_ID` AS `CURRENT_VERSION_ID`
    FROM
        `rm_program` `p`
        LEFT JOIN `rm_program_health_area` `pha` ON `p`.`PROGRAM_ID` = `pha`.`PROGRAM_ID`
        LEFT JOIN `rm_program_funding_source` `pfs` ON `p`.`PROGRAM_ID` = `pfs`.`PROGRAM_ID`
        LEFT JOIN `rm_program_procurement_agent` `ppa` ON `p`.`PROGRAM_ID` = `ppa`.`PROGRAM_ID`
        LEFT JOIN `ap_label` `pl` ON `p`.`LABEL_ID` = `pl`.`LABEL_ID`
        WHERE p.PROGRAM_TYPE_ID IN (1,2)
    GROUP BY `p`.`PROGRAM_ID`;


USE `fasp`;
CREATE  OR REPLACE VIEW `vw_template_program` AS
    SELECT 
        `p`.`PROGRAM_ID` AS `PROGRAM_ID`,
        `p`.`PROGRAM_CODE` AS `PROGRAM_CODE`,
        `p`.`REALM_COUNTRY_ID` AS `REALM_COUNTRY_ID`,
        GROUP_CONCAT(DISTINCT `pha`.`HEALTH_AREA_ID`
            SEPARATOR ',') AS `HEALTH_AREA_ID`,
        GROUP_CONCAT(DISTINCT `pfs`.`FUNDING_SOURCE_ID`
            SEPARATOR ',') AS `FUNDING_SOURCE_ID`,
        GROUP_CONCAT(DISTINCT `ppa`.`PROCUREMENT_AGENT_ID`
            SEPARATOR ',') AS `PROCUREMENT_AGENT_ID`,
        `p`.`ORGANISATION_ID` AS `ORGANISATION_ID`,
        `p`.`LABEL_ID` AS `LABEL_ID`,
        `p`.`PROGRAM_MANAGER_USER_ID` AS `PROGRAM_MANAGER_USER_ID`,
        `p`.`PROGRAM_NOTES` AS `PROGRAM_NOTES`,
        `p`.`AIR_FREIGHT_PERC` AS `AIR_FREIGHT_PERC`,
        `p`.`SEA_FREIGHT_PERC` AS `SEA_FREIGHT_PERC`,
        `p`.`ROAD_FREIGHT_PERC` AS `ROAD_FREIGHT_PERC`,
        `p`.`PLANNED_TO_SUBMITTED_LEAD_TIME` AS `PLANNED_TO_SUBMITTED_LEAD_TIME`,
        `p`.`SUBMITTED_TO_APPROVED_LEAD_TIME` AS `SUBMITTED_TO_APPROVED_LEAD_TIME`,
        `p`.`APPROVED_TO_SHIPPED_LEAD_TIME` AS `APPROVED_TO_SHIPPED_LEAD_TIME`,
        `p`.`SHIPPED_TO_ARRIVED_BY_AIR_LEAD_TIME` AS `SHIPPED_TO_ARRIVED_BY_AIR_LEAD_TIME`,
        `p`.`SHIPPED_TO_ARRIVED_BY_SEA_LEAD_TIME` AS `SHIPPED_TO_ARRIVED_BY_SEA_LEAD_TIME`,
        `p`.`SHIPPED_TO_ARRIVED_BY_ROAD_LEAD_TIME` AS `SHIPPED_TO_ARRIVED_BY_ROAD_LEAD_TIME`,
        `p`.`ARRIVED_TO_DELIVERED_LEAD_TIME` AS `ARRIVED_TO_DELIVERED_LEAD_TIME`,
        `p`.`NO_OF_MONTHS_IN_PAST_FOR_BOTTOM_DASHBOARD` AS `NO_OF_MONTHS_IN_PAST_FOR_BOTTOM_DASHBOARD`,
        `p`.`NO_OF_MONTHS_IN_FUTURE_FOR_BOTTOM_DASHBOARD` AS `NO_OF_MONTHS_IN_FUTURE_FOR_BOTTOM_DASHBOARD`,
        `p`.`CURRENT_VERSION_ID` AS `CURRENT_VERSION_ID`,
        `p`.`ACTIVE` AS `ACTIVE`,
        `p`.`CREATED_BY` AS `CREATED_BY`,
        `p`.`CREATED_DATE` AS `CREATED_DATE`,
        `p`.`LAST_MODIFIED_BY` AS `LAST_MODIFIED_BY`,
        `p`.`LAST_MODIFIED_DATE` AS `LAST_MODIFIED_DATE`,
        `pl`.`LABEL_EN` AS `LABEL_EN`,
        `pl`.`LABEL_FR` AS `LABEL_FR`,
        `pl`.`LABEL_SP` AS `LABEL_SP`,
        `pl`.`LABEL_PR` AS `LABEL_PR`,
        `p`.`PROGRAM_TYPE_ID` AS `PROGRAM_TYPE_ID`
    FROM
        `rm_program` `p`
        LEFT JOIN `rm_program_health_area` `pha` ON `p`.`PROGRAM_ID` = `pha`.`PROGRAM_ID`
        LEFT JOIN `rm_program_funding_source` `pfs` ON `p`.`PROGRAM_ID` = `pfs`.`PROGRAM_ID`
        LEFT JOIN `rm_program_procurement_agent` `ppa` ON `p`.`PROGRAM_ID` = `ppa`.`PROGRAM_ID`
        LEFT JOIN `ap_label` `pl` ON `p`.`LABEL_ID` = `pl`.`LABEL_ID`
    WHERE
        `p`.`PROGRAM_TYPE_ID` = 3
    GROUP BY `p`.`PROGRAM_ID`;


USE `fasp`;
DROP procedure IF EXISTS `create_budgets_for_template_program`;

USE `fasp`;
DROP procedure IF EXISTS `fasp`.`create_budgets_for_template_program`;
;

DELIMITER $$
USE `fasp`$$
CREATE DEFINER=`faspUser`@`localhost` PROCEDURE `create_budgets_for_template_program`(VAR_TEMPLATE_PROGRAM_ID INT, VAR_PROGRAM_ID INT, VAR_CREATED_BY INT, VAR_CREATED_DATE DATETIME)
BEGIN

    DECLARE VAR_FINISHED INTEGER DEFAULT 0;
    DECLARE VAR_BUDGET_ID INTEGER DEFAULT 0;

    DEClARE curBudget CURSOR FOR 
        SELECT b.BUDGET_ID FROM rm_budget_program bp LEFT JOIN rm_budget b ON bp.BUDGET_ID=b.BUDGET_ID WHERE bp.PROGRAM_ID=VAR_PROGRAM_ID;

    DECLARE CONTINUE HANDLER 
        FOR NOT FOUND SET VAR_FINISHED = 1;

    SET @varTemplateProgramId = VAR_TEMPLATE_PROGRAM_ID;
    SET @varProgramId = VAR_PROGRAM_ID;
    SET @varUserId = VAR_CREATED_BY;
    SET @varCurTime = VAR_CREATED_DATE;
    
    OPEN curBudget;
    getBudgetList: LOOP
    FETCH curBudget INTO VAR_BUDGET_ID;
    IF VAR_FINISHED = 1 THEN 
        LEAVE getBudgetList;
    END IF;

        INSERT INTO log VALUES (null, now(), CONCAT("Starting loop for ",VAR_BUDGET_ID)); 
        
        INSERT INTO ap_label SELECT null, l.LABEL_EN, l.LABEL_FR, l.LABEL_SP, l.LABEL_PR, @varUserId, @varCurTime, @varUserId, @varCurTime, l.SOURCE_ID FROM rm_budget b LEFT JOIN ap_label l ON b.LABEL_ID=l.LABEL_ID WHERE b.BUDGET_ID=VAR_BUDGET_ID;
        SELECT LAST_INSERT_ID() INTO @budgetLabelId; 
        
        INSERT INTO log VALUES (null, now(), CONCAT("Label created ",@budgetLabelId));
        
        INSERT INTO rm_budget 
        SELECT 
            null, CONCAT(@varTemplateProgramId, "-", IF(LEFT(b.BUDGET_CODE, LENGTH(@programId))=@programId, right(b.BUDGET_CODE,LENGTH(b.BUDGET_CODE)-length(@programId)-1),b.BUDGET_CODE)), b.REALM_ID, b.FUNDING_SOURCE_ID, @budgetLabelId, 
            b.CURRENCY_ID, b.BUDGET_AMT, b.CONVERSION_RATE_TO_USD, b.START_DATE, b.STOP_DATE, b.NOTES, b.ACTIVE, @varUserId, @varCurTime, @varUserId, @varCurTime, b.BUDGET_ID
        FROM rm_budget b 
        WHERE b.BUDGET_ID=VAR_BUDGET_ID;
        SELECT LAST_INSERT_ID() INTO @newBudgetId;
        
        INSERT INTO log VALUES (null, now(), CONCAT("Budget created ",@newBudgetId));
        
        INSERT INTO rm_budget_program VALUES (null, @newBudgetId, @varTemplateProgramId);
        
        INSERT INTO log VALUES (null, now(), CONCAT("Inserted into Budget-Program (",@newBudgetId,",",@varTemplateProgramId,")"));
        
        END LOOP getBudgetList;

END$$

DELIMITER ;
;


USE `fasp`;
DROP procedure IF EXISTS `getConsumptionDataNew`;

USE `fasp`;
DROP procedure IF EXISTS `fasp`.`getConsumptionDataNew`;
;

DELIMITER $$
USE `fasp`$$
CREATE DEFINER=`faspUser`@`localhost` PROCEDURE `getConsumptionDataNew`(PROGRAM_ID INT(10), VERSION_ID INT (10), PLANNING_UNIT_ACTIVE TINYINT(1), CUT_OFF_DATE DATE)
BEGIN
    SET @programId = PROGRAM_ID;
    SET @versionId = VERSION_ID;
    SET @planningUmitActive= PLANNING_UNIT_ACTIVE;
    SET @cutOffDate = CUT_OFF_DATE;
    SET @useCutOff = false; 
    IF @cutOffDate is not null && LENGTH(@cutOffDate)!=0 THEN
        SET @useCutOff = true;
    END IF;
    IF @versionId = -1 THEN 
        SELECT MAX(pv.VERSION_ID) into @versionId FROM rm_program_version pv where pv.PROGRAM_ID=@programId;
    END IF;

    SELECT 
        ct.*, ctbi.CONSUMPTION_TRANS_BATCH_INFO_ID, bi.PLANNING_UNIT_ID `BATCH_PLANNING_UNIT_ID`, ctbi.BATCH_ID, bi.BATCH_NO, bi.AUTO_GENERATED, bi.EXPIRY_DATE, bi.CREATED_DATE `BATCH_CREATED_DATE`, ctbi.CONSUMPTION_QTY `BATCH_QTY`
    FROM (
        SELECT 
            cons.CONSUMPTION_ID, ct.CONSUMPTION_DATE, ct.CONSUMPTION_RCPU_QTY, ct.CONSUMPTION_QTY, ct.DAYS_OF_STOCK_OUT, ct.ACTUAL_FLAG, ct.VERSION_ID, ct.NOTES, ct.CONSUMPTION_TRANS_ID,
            p.PROGRAM_ID, p.LABEL_ID `PROGRAM_LABEL_ID`, pl.LABEL_EN `PROGRAM_LABEL_EN`, pl.LABEL_FR `PROGRAM_LABEL_FR`, pl.LABEL_SP `PROGRAM_LABEL_SP`, pl.LABEL_PR `PROGRAM_LABEL_PR`,
            r.REGION_ID, r.LABEL_ID `REGION_LABEL_ID`, r.LABEL_EN `REGION_LABEL_EN`, r.LABEL_FR `REGION_LABEL_FR`, r.LABEL_SP `REGION_LABEL_SP`, r.LABEL_PR `REGION_LABEL_PR`,
            rcpu.REALM_COUNTRY_PLANNING_UNIT_ID, rcpu.LABEL_ID `RCPU_LABEL_ID`, rcpu.LABEL_EN `RCPU_LABEL_EN`, rcpu.LABEL_FR `RCPU_LABEL_FR`, rcpu.LABEL_SP `RCPU_LABEL_SP`, rcpu.LABEL_PR `RCPU_LABEL_PR`, 
            IF (rcpu.CONVERSION_METHOD IS NULL OR rcpu.CONVERSION_METHOD=1, rcpu.CONVERSION_NUMBER, IF(rcpu.CONVERSION_METHOD=2, 1/rcpu.CONVERSION_NUMBER, 0)) `MULTIPLIER`, pu.MULTIPLIER `CONVERSION_FACTOR`,
            pu.PLANNING_UNIT_ID, pu.LABEL_ID `PLANNING_UNIT_LABEL_ID`, pu.LABEL_EN `PLANNING_UNIT_LABEL_EN`, pu.LABEL_FR `PLANNING_UNIT_LABEL_FR`, pu.LABEL_SP `PLANNING_UNIT_LABEL_SP`, pu.LABEL_PR `PLANNING_UNIT_LABEL_PR`,
            fu.FORECASTING_UNIT_ID, fu.LABEL_ID `FORECASTING_UNIT_LABEL_ID`, fu.LABEL_EN `FORECASTING_UNIT_LABEL_EN`, fu.LABEL_FR `FORECASTING_UNIT_LABEL_FR`, fu.LABEL_SP `FORECASTING_UNIT_LABEL_SP`, fu.LABEL_PR `FORECASTING_UNIT_LABEL_PR`,
            pc.PRODUCT_CATEGORY_ID, pc.LABEL_ID `PRODUCT_CATEGORY_LABEL_ID`, pc.LABEL_EN `PRODUCT_CATEGORY_LABEL_EN`, pc.LABEL_FR `PRODUCT_CATEGORY_LABEL_FR`, pc.LABEL_SP `PRODUCT_CATEGORY_LABEL_SP`, pc.LABEL_PR `PRODUCT_CATEGORY_LABEL_PR`,
            ds.DATA_SOURCE_ID, ds.LABEL_ID `DATA_SOURCE_LABEL_ID`, ds.LABEL_EN `DATA_SOURCE_LABEL_EN`, ds.LABEL_FR `DATA_SOURCE_LABEL_FR`, ds.LABEL_SP `DATA_SOURCE_LABEL_SP`, ds.LABEL_PR `DATA_SOURCE_LABEL_PR`,
            cb.USER_ID `CB_USER_ID`, cb.USERNAME `CB_USERNAME`, cons.CREATED_DATE, lmb.USER_ID `LMB_USER_ID`, lmb.USERNAME `LMB_USERNAME`, ct.LAST_MODIFIED_DATE, ct.ACTIVE
        FROM (SELECT ct.CONSUMPTION_ID, MAX(ct.VERSION_ID) MAX_VERSION_ID FROM rm_consumption c LEFT JOIN rm_consumption_trans ct ON c.CONSUMPTION_ID=ct.CONSUMPTION_ID WHERE (@versionId=-1 OR ct.VERSION_ID<=@versionId) AND c.PROGRAM_ID=@programId GROUP BY ct.CONSUMPTION_ID) tc 
        LEFT JOIN rm_consumption cons ON tc.CONSUMPTION_ID=cons.CONSUMPTION_ID
        LEFT JOIN rm_consumption_trans ct ON tc.CONSUMPTION_ID=ct.CONSUMPTION_ID AND tc.MAX_VERSION_ID=ct.VERSION_ID
        LEFT JOIN rm_program p ON cons.PROGRAM_ID=p.PROGRAM_ID
        LEFT JOIN ap_label pl ON p.LABEL_ID=pl.LABEL_ID
        LEFT JOIN vw_region r ON ct.REGION_ID=r.REGION_ID
        LEFT JOIN vw_realm_country_planning_unit rcpu ON ct.REALM_COUNTRY_PLANNING_UNIT_ID=rcpu.REALM_COUNTRY_PLANNING_UNIT_ID
        LEFT JOIN vw_planning_unit pu ON ct.PLANNING_UNIT_ID=pu.PLANNING_UNIT_ID
        LEFT JOIN rm_program_planning_unit ppu ON ppu.PLANNING_UNIT_ID=pu.PLANNING_UNIT_ID AND ppu.PROGRAM_ID=p.PROGRAM_ID
        LEFT JOIN vw_forecasting_unit fu ON pu.FORECASTING_UNIT_ID=fu.FORECASTING_UNIT_ID
        LEFT JOIN vw_product_category pc ON fu.PRODUCT_CATEGORY_ID=pc.PRODUCT_CATEGORY_ID
        LEFT JOIN vw_data_source ds ON ct.DATA_SOURCE_ID=ds.DATA_SOURCE_ID
        LEFT JOIN us_user cb ON cons.CREATED_BY=cb.USER_ID
        LEFT JOIN us_user lmb ON ct.LAST_MODIFIED_BY=lmb.USER_ID
    ) ct 
    LEFT JOIN rm_consumption_trans_batch_info ctbi ON ct.CONSUMPTION_TRANS_ID=ctbi.CONSUMPTION_TRANS_ID
    LEFT JOIN rm_batch_info bi ON ctbi.BATCH_ID=bi.BATCH_ID
    LEFT JOIN rm_program_planning_unit ppu ON ppu.PROGRAM_ID=@programId AND ppu.PLANNING_UNIT_ID=ct.PLANNING_UNIT_ID
    WHERE (@planningUmitActive = FALSE OR ppu.ACTIVE) AND (@useCutOff = FALSE OR (@useCutOff = TRUE AND ct.CONSUMPTION_DATE>=DATE_SUB(@cutOffDate,INTERVAL ppu.MONTHS_IN_PAST_FOR_AMC MONTH)))
    ORDER BY ct.PLANNING_UNIT_ID, ct.REGION_ID, ct.CONSUMPTION_DATE, ct.ACTUAL_FLAG, bi.EXPIRY_DATE, bi.BATCH_ID;
END$$

DELIMITER ;
;


USE `fasp`;
DROP procedure IF EXISTS `getInventoryDataNew`;

USE `fasp`;
DROP procedure IF EXISTS `fasp`.`getInventoryDataNew`;
;

DELIMITER $$
USE `fasp`$$
CREATE DEFINER=`faspUser`@`localhost` PROCEDURE `getInventoryDataNew`(PROGRAM_ID INT(10), VERSION_ID INT (10), PLANNING_UNIT_ACTIVE TINYINT(1), CUT_OFF_DATE DATE)
BEGIN
    SET @programId = PROGRAM_ID;
    SET @versionId = VERSION_ID;
    SET @planningUnitActive = PLANNING_UNIT_ACTIVE;
    SET @cutOffDate = CUT_OFF_DATE; 
    SET @useCutOff = false;
    IF @cutOffDate is not null && LENGTH(@cutOffDate)!=0 THEN
        SET @useCutOff = true;
    END IF;
    IF @versionId = -1 THEN
        SELECT MAX(pv.VERSION_ID) into @versionId FROM rm_program_version pv where pv.PROGRAM_ID=@programId;
    END IF;
    
    SET @oldRCPU = 0;
    SET @oldAdjustment = 0;
    SET @bal = 0;
    
    SELECT @useCutOff, a.*, itbi.INVENTORY_TRANS_BATCH_INFO_ID, itbi.BATCH_ID, bi.PLANNING_UNIT_ID `BATCH_PLANNING_UNIT_ID`, bi.BATCH_NO, bi.AUTO_GENERATED, bi.EXPIRY_DATE, itbi.ACTUAL_QTY `BATCH_ACTUAL_QTY`, bi.CREATED_DATE `BATCH_CREATED_DATE`, itbi.ADJUSTMENT_QTY `BATCH_ADJUSTMENT_QTY` 
    FROM (
        SELECT 
            der.*, 
            @oldAdjustment:=IF(@oldRCPU!=der.REALM_COUNTRY_PLANNING_UNIT_ID, 0, @oldAdjustment) `oldAdjustment`,
            @bal:=IF(@oldRCPU!=der.REALM_COUNTRY_PLANNING_UNIT_ID, 0, @bal+@oldAdjustment) `EXPECTED_BAL`, 
            @oldRCPU := der.REALM_COUNTRY_PLANNING_UNIT_ID `oldRCPU`,
            @oldAdjustment:=der.ADJUSTMENT_QTY
        FROM (
            SELECT 
                it.INVENTORY_ID, it.INVENTORY_DATE, it.ACTUAL_QTY, it.ADJUSTMENT_QTY, IF (rcpu.CONVERSION_METHOD IS NULL OR rcpu.CONVERSION_METHOD=1, rcpu.CONVERSION_NUMBER, IF(rcpu.CONVERSION_METHOD=2, 1/rcpu.CONVERSION_NUMBER, 0)) `MULTIPLIER`, pu.MULTIPLIER `CONVERSION_FACTOR`, it.VERSION_ID, it.NOTES, it.INVENTORY_TRANS_ID,
                p.PROGRAM_ID, pl.LABEL_ID `PROGRAM_LABEL_ID`, pl.LABEL_EN `PROGRAM_LABEL_EN`, pl.LABEL_FR `PROGRAM_LABEL_FR`, pl.LABEL_SP `PROGRAM_LABEL_SP`, pl.LABEL_PR `PROGRAM_LABEL_PR`,
                r.REGION_ID, r.LABEL_ID `REGION_LABEL_ID`, r.LABEL_EN `REGION_LABEL_EN`, r.LABEL_FR `REGION_LABEL_FR`, r.LABEL_SP `REGION_LABEL_SP`, r.LABEL_PR `REGION_LABEL_PR`,
                rcpu.REALM_COUNTRY_PLANNING_UNIT_ID, rcpu.LABEL_ID `REALM_COUNTRY_PLANNING_UNIT_LABEL_ID`, rcpu.LABEL_EN `REALM_COUNTRY_PLANNING_UNIT_LABEL_EN`, rcpu.LABEL_FR `REALM_COUNTRY_PLANNING_UNIT_LABEL_FR`, rcpu.LABEL_SP `REALM_COUNTRY_PLANNING_UNIT_LABEL_SP`, rcpu.LABEL_PR `REALM_COUNTRY_PLANNING_UNIT_LABEL_PR`,
                pu.PLANNING_UNIT_ID, pu.LABEL_ID `PLANNING_UNIT_LABEL_ID`, pu.LABEL_EN `PLANNING_UNIT_LABEL_EN`, pu.LABEL_FR `PLANNING_UNIT_LABEL_FR`, pu.LABEL_SP `PLANNING_UNIT_LABEL_SP`, pu.LABEL_PR `PLANNING_UNIT_LABEL_PR`,
                fu.FORECASTING_UNIT_ID, fu.LABEL_ID `FORECASTING_UNIT_LABEL_ID`, fu.LABEL_EN `FORECASTING_UNIT_LABEL_EN`, fu.LABEL_FR `FORECASTING_UNIT_LABEL_FR`, fu.LABEL_SP `FORECASTING_UNIT_LABEL_SP`, fu.LABEL_PR `FORECASTING_UNIT_LABEL_PR`,
                pc.PRODUCT_CATEGORY_ID, pc.LABEL_ID `PRODUCT_CATEGORY_LABEL_ID`, pc.LABEL_EN `PRODUCT_CATEGORY_LABEL_EN`, pc.LABEL_FR `PRODUCT_CATEGORY_LABEL_FR`, pc.LABEL_SP `PRODUCT_CATEGORY_LABEL_SP`, pc.LABEL_PR `PRODUCT_CATEGORY_LABEL_PR`,
                ds.DATA_SOURCE_ID, ds.LABEL_ID `DATA_SOURCE_LABEL_ID`, ds.LABEL_EN `DATA_SOURCE_LABEL_EN`, ds.LABEL_FR `DATA_SOURCE_LABEL_FR`, ds.LABEL_SP `DATA_SOURCE_LABEL_SP`, ds.LABEL_PR `DATA_SOURCE_LABEL_PR`,
                u.UNIT_ID, u.UNIT_CODE, u.LABEL_ID `UNIT_LABEL_ID`, u.LABEL_EN `UNIT_LABEL_EN`, u.LABEL_FR `UNIT_LABEL_FR`, u.LABEL_SP `UNIT_LABEL_SP`, u.LABEL_PR `UNIT_LABEL_PR`,
                cb.USER_ID `CB_USER_ID`, cb.USERNAME `CB_USERNAME`, i.CREATED_DATE, lmb.USER_ID `LMB_USER_ID`, lmb.USERNAME `LMB_USERNAME`, it.LAST_MODIFIED_DATE, it.ACTIVE, it.ADD_NEW_BATCH
            FROM (SELECT i.INVENTORY_ID, MAX(it.VERSION_ID) MAX_VERSION_ID FROM rm_inventory i LEFT JOIN rm_inventory_trans it ON i.INVENTORY_ID=it.INVENTORY_ID WHERE i.PROGRAM_ID=@programId AND (it.VERSION_ID<=@versionId OR @versionId=-1) GROUP BY i.INVENTORY_ID) tc 
            LEFT JOIN rm_inventory i ON tc.INVENTORY_ID=i.INVENTORY_ID
            LEFT JOIN rm_inventory_trans it ON tc.INVENTORY_ID=it.INVENTORY_ID AND tc.MAX_VERSION_ID=it.VERSION_ID
            LEFT JOIN rm_program p ON i.PROGRAM_ID=p.PROGRAM_ID
            LEFT JOIN ap_label pl ON p.LABEL_ID=pl.LABEL_ID
            LEFT JOIN vw_region r ON it.REGION_ID=r.REGION_ID
            LEFT JOIN vw_realm_country_planning_unit rcpu ON it.REALM_COUNTRY_PLANNING_UNIT_ID=rcpu.REALM_COUNTRY_PLANNING_UNIT_ID
            LEFT JOIN vw_planning_unit pu ON rcpu.PLANNING_UNIT_ID=pu.PLANNING_UNIT_ID
            LEFT JOIN vw_forecasting_unit fu ON pu.FORECASTING_UNIT_ID=fu.FORECASTING_UNIT_ID
            LEFT JOIN vw_product_category pc ON fu.PRODUCT_CATEGORY_ID=pc.PRODUCT_CATEGORY_ID
            LEFT JOIN vw_data_source ds ON it.DATA_SOURCE_ID=ds.DATA_SOURCE_ID
            LEFT JOIN vw_unit u ON rcpu.UNIT_ID=u.UNIT_ID
            LEFT JOIN us_user cb ON i.CREATED_BY=cb.USER_ID
            LEFT JOIN us_user lmb ON it.LAST_MODIFIED_BY=lmb.USER_ID
        ) as der 
        ORDER BY der.PLANNING_UNIT_ID, der.REALM_COUNTRY_PLANNING_UNIT_ID, der.REGION_ID, der.INVENTORY_DATE
    ) a 
    LEFT JOIN rm_inventory_trans_batch_info itbi ON a.INVENTORY_TRANS_ID=itbi.INVENTORY_TRANS_ID
    LEFT JOIN rm_batch_info bi ON itbi.BATCH_ID=bi.BATCH_ID
    LEFT JOIN rm_program_planning_unit ppu ON a.PLANNING_UNIT_ID=ppu.PLANNING_UNIT_ID AND ppu.PROGRAM_ID=@programId
    WHERE (@planningUnitActive = FALSE OR ppu.ACTIVE) AND (@useCutOff = FALSE OR (@useCutOff = TRUE AND a.INVENTORY_DATE>=@cutOffDate))
    ORDER BY a.PLANNING_UNIT_ID, a.REALM_COUNTRY_PLANNING_UNIT_ID, a.REGION_ID, a.INVENTORY_DATE, bi.EXPIRY_DATE, bi.BATCH_ID;
END$$

DELIMITER ;
;

USE `fasp`;
DROP procedure IF EXISTS `getShipmentDataNew`;

USE `fasp`;
DROP procedure IF EXISTS `fasp`.`getShipmentDataNew`;
;

DELIMITER $$
USE `fasp`$$
CREATE DEFINER=`faspUser`@`localhost` PROCEDURE `getShipmentDataNew`(PROGRAM_ID INT(10), VERSION_ID INT (10), SHIPMENT_ACTIVE TINYINT(1), PLANNING_UNIT_ACTIVE TINYINT(1), CUT_OFF_DATE DATE)
BEGIN
    SET @programId = PROGRAM_ID;
    SET @versionId = VERSION_ID;
    SET @shipmentActive = SHIPMENT_ACTIVE;
    SET @planningUnitActive = PLANNING_UNIT_ACTIVE;
    SET @sql1 = "";	
    SET @cutOffDate = CUT_OFF_DATE; 
    SET @useCutOff = false; 
    IF @cutOffDate is not null && LENGTH(@cutOffDate)!=0 THEN
        SET @useCutOff = true;
    END IF;
    IF @versionId = -1 THEN
        SELECT MAX(pv.VERSION_ID) INTO @versionId FROM rm_program_version pv WHERE pv.PROGRAM_ID=@programId;
    END IF;
    
    SELECT 
        st.*, stbi.SHIPMENT_TRANS_BATCH_INFO_ID, stbi.BATCH_ID, bi.PLANNING_UNIT_ID `BATCH_PLANNING_UNIT_ID`, bi.BATCH_NO, bi.AUTO_GENERATED, bi.EXPIRY_DATE, bi.CREATED_DATE `BATCH_CREATED_DATE`, stbi.BATCH_SHIPMENT_QTY `BATCH_SHIPMENT_QTY` 
    FROM (
        SELECT
            s.SHIPMENT_ID, s.PARENT_SHIPMENT_ID, st.EXPECTED_DELIVERY_DATE, st.PLANNED_DATE, st.SUBMITTED_DATE, st.APPROVED_DATE, st.SHIPPED_DATE, st.ARRIVED_DATE, st.RECEIVED_DATE, st.SHIPMENT_QTY, st.SHIPMENT_RCPU_QTY, pu.MULTIPLIER `CONVERSION_FACTOR`, st.RATE, st.PRODUCT_COST, st.FREIGHT_COST, st.AUTO_GENERATED_FREIGHT, st.SHIPMENT_MODE, s.SUGGESTED_QTY, st.ACCOUNT_FLAG, st.ERP_FLAG, st.ORDER_NO, st.PRIME_LINE_NO, st.VERSION_ID, st.NOTES, st.SHIPMENT_TRANS_ID, st.PARENT_LINKED_SHIPMENT_ID,
            p.PROGRAM_ID, pl.LABEL_ID `PROGRAM_LABEL_ID`, pl.LABEL_EN `PROGRAM_LABEL_EN`, pl.LABEL_FR `PROGRAM_LABEL_FR`, pl.LABEL_SP `PROGRAM_LABEL_SP`, pl.LABEL_PR `PROGRAM_LABEL_PR`,
            pa.PROCUREMENT_AGENT_ID, pa.PROCUREMENT_AGENT_CODE, pa.`COLOR_HTML_CODE`, pa.LABEL_ID `PROCUREMENT_AGENT_LABEL_ID`, pa.LABEL_EN `PROCUREMENT_AGENT_LABEL_EN`, pa.LABEL_FR `PROCUREMENT_AGENT_LABEL_FR`, pa.LABEL_SP `PROCUREMENT_AGENT_LABEL_SP`, pa.LABEL_PR `PROCUREMENT_AGENT_LABEL_PR`,
            pu.PLANNING_UNIT_ID, pu.LABEL_ID `PLANNING_UNIT_LABEL_ID`, pu.LABEL_EN `PLANNING_UNIT_LABEL_EN`, pu.LABEL_FR `PLANNING_UNIT_LABEL_FR`, pu.LABEL_SP `PLANNING_UNIT_LABEL_SP`, pu.LABEL_PR `PLANNING_UNIT_LABEL_PR`,
            fu.FORECASTING_UNIT_ID, fu.LABEL_ID `FORECASTING_UNIT_LABEL_ID`, fu.LABEL_EN `FORECASTING_UNIT_LABEL_EN`, fu.LABEL_FR `FORECASTING_UNIT_LABEL_FR`, fu.LABEL_SP `FORECASTING_UNIT_LABEL_SP`, fu.LABEL_PR `FORECASTING_UNIT_LABEL_PR`,
            pc.PRODUCT_CATEGORY_ID, pc.LABEL_ID `PRODUCT_CATEGORY_LABEL_ID`, pc.LABEL_EN `PRODUCT_CATEGORY_LABEL_EN`, pc.LABEL_FR `PRODUCT_CATEGORY_LABEL_FR`, pc.LABEL_SP `PRODUCT_CATEGORY_LABEL_SP`, pc.LABEL_PR `PRODUCT_CATEGORY_LABEL_PR`,
            pru.PROCUREMENT_UNIT_ID, pru.LABEL_ID `PROCUREMENT_UNIT_LABEL_ID`, pru.LABEL_EN `PROCUREMENT_UNIT_LABEL_EN`, pru.LABEL_FR `PROCUREMENT_UNIT_LABEL_FR`, pru.LABEL_SP `PROCUREMENT_UNIT_LABEL_SP`, pru.LABEL_PR `PROCUREMENT_UNIT_LABEL_PR`,
            rcpu.REALM_COUNTRY_PLANNING_UNIT_ID `RCPU_ID`, rcpu.LABEL_ID `RCPU_LABEL_ID`, rcpu.LABEL_EN `RCPU_LABEL_EN`, rcpu.LABEL_FR `RCPU_LABEL_FR`, rcpu.LABEL_SP `RCPU_LABEL_SP`, rcpu.LABEL_PR `RCPU_LABEL_PR`, IF (rcpu.CONVERSION_METHOD IS NULL OR rcpu.CONVERSION_METHOD=1, rcpu.CONVERSION_NUMBER, IF(rcpu.CONVERSION_METHOD=2, 1/rcpu.CONVERSION_NUMBER, 0)) `RCPU_MULTIPLIER`,
            su.SUPPLIER_ID, su.LABEL_ID `SUPPLIER_LABEL_ID`, su.LABEL_EN `SUPPLIER_LABEL_EN`, su.LABEL_FR `SUPPLIER_LABEL_FR`, su.LABEL_SP `SUPPLIER_LABEL_SP`, su.LABEL_PR `SUPPLIER_LABEL_PR`,
            shs.SHIPMENT_STATUS_ID, shs.LABEL_ID `SHIPMENT_STATUS_LABEL_ID`, shs.LABEL_EN `SHIPMENT_STATUS_LABEL_EN`, shs.LABEL_FR `SHIPMENT_STATUS_LABEL_FR`, shs.LABEL_SP `SHIPMENT_STATUS_LABEL_SP`, shs.LABEL_PR `SHIPMENT_STATUS_LABEL_PR`,
            ds.DATA_SOURCE_ID, ds.LABEL_ID `DATA_SOURCE_LABEL_ID`, ds.LABEL_EN `DATA_SOURCE_LABEL_EN`, ds.LABEL_FR `DATA_SOURCE_LABEL_FR`, ds.LABEL_SP `DATA_SOURCE_LABEL_SP`, ds.LABEL_PR `DATA_SOURCE_LABEL_PR`,
            sc.CURRENCY_ID `SHIPMENT_CURRENCY_ID`, sc.`CURRENCY_CODE` `SHIPMENT_CURRENCY_CODE`, s.CONVERSION_RATE_TO_USD `SHIPMENT_CONVERSION_RATE_TO_USD`, 
            sc.LABEL_ID `SHIPMENT_CURRENCY_LABEL_ID`, sc.LABEL_EN `SHIPMENT_CURRENCY_LABEL_EN`, sc.LABEL_FR `SHIPMENT_CURRENCY_LABEL_FR`, sc.LABEL_SP `SHIPMENT_CURRENCY_LABEL_SP`, sc.LABEL_PR `SHIPMENT_CURRENCY_LABEL_PR`,
            st.EMERGENCY_ORDER, st.LOCAL_PROCUREMENT, 
            cb.USER_ID `CB_USER_ID`, cb.USERNAME `CB_USERNAME`, s.CREATED_DATE, lmb.USER_ID `LMB_USER_ID`, lmb.USERNAME `LMB_USERNAME`, st.LAST_MODIFIED_DATE, st.ACTIVE,
            bc.CURRENCY_ID `BUDGET_CURRENCY_ID`, bc.CURRENCY_CODE `BUDGET_CURRENCY_CODE`, b.CONVERSION_RATE_TO_USD `BUDGET_CURRENCY_CONVERSION_RATE_TO_USD`, bc.LABEL_ID `BUDGET_CURRENCY_LABEL_ID`, bc.LABEL_EN `BUDGET_CURRENCY_LABEL_EN`, bc.LABEL_FR `BUDGET_CURRENCY_LABEL_FR`, bc.LABEL_SP `BUDGET_CURRENCY_LABEL_SP`, bc.LABEL_PR `BUDGET_CURRENCY_LABEL_PR`, 
            b.BUDGET_ID, b.BUDGET_CODE, b.LABEL_ID `BUDGET_LABEL_ID`, b.LABEL_EN `BUDGET_LABEL_EN`, b.LABEL_FR `BUDGET_LABEL_FR`, b.LABEL_SP `BUDGET_LABEL_SP`, b.LABEL_PR `BUDGET_LABEL_PR`,
            fs.FUNDING_SOURCE_ID, fs.FUNDING_SOURCE_CODE, fs.LABEL_ID `FUNDING_SOURCE_LABEL_ID`, fs.LABEL_EN `FUNDING_SOURCE_LABEL_EN`, fs.LABEL_FR `FUNDING_SOURCE_LABEL_FR`, fs.LABEL_SP `FUNDING_SOURCE_LABEL_SP`, fs.LABEL_PR `FUNDING_SOURCE_LABEL_PR`
        FROM (
            SELECT st.SHIPMENT_ID, MAX(st.VERSION_ID) MAX_VERSION_ID FROM rm_shipment s LEFT JOIN rm_shipment_trans st ON s.SHIPMENT_ID=st.SHIPMENT_ID WHERE (@versiONId=-1 OR st.VERSION_ID<=@versiONId) AND s.PROGRAM_ID=@programId GROUP BY st.SHIPMENT_ID
        ) ts 
        LEFT JOIN rm_shipment s ON ts.SHIPMENT_ID=s.SHIPMENT_ID
        LEFT JOIN rm_shipment_trans st ON ts.SHIPMENT_ID=st.SHIPMENT_ID AND ts.MAX_VERSION_ID=st.VERSION_ID
        LEFT JOIN rm_program p ON s.PROGRAM_ID=p.PROGRAM_ID
        LEFT JOIN ap_label pl ON p.LABEL_ID=pl.LABEL_ID
        LEFT JOIN vw_procurement_agent pa ON st.PROCUREMENT_AGENT_ID=pa.PROCUREMENT_AGENT_ID
        LEFT JOIN vw_planning_unit pu ON st.PLANNING_UNIT_ID=pu.PLANNING_UNIT_ID
        LEFT JOIN vw_realm_country_planning_unit rcpu ON st.REALM_COUNTRY_PLANNING_UNIT_ID=rcpu.REALM_COUNTRY_PLANNING_UNIT_ID
        LEFT JOIN vw_forecasting_unit fu ON pu.FORECASTING_UNIT_ID=fu.FORECASTING_UNIT_ID
        LEFT JOIN vw_product_category pc ON fu.PRODUCT_CATEGORY_ID=pc.PRODUCT_CATEGORY_ID
        LEFT JOIN vw_procurement_unit pru ON st.PROCUREMENT_UNIT_ID=pru.PROCUREMENT_UNIT_ID
        LEFT JOIN vw_supplier su ON st.SUPPLIER_ID=su.SUPPLIER_ID
        LEFT JOIN vw_shipment_status shs ON st.SHIPMENT_STATUS_ID=shs.SHIPMENT_STATUS_ID
        LEFT JOIN vw_data_source ds ON st.DATA_SOURCE_ID=ds.DATA_SOURCE_ID
        LEFT JOIN us_user cb ON s.CREATED_BY=cb.USER_ID
        LEFT JOIN us_user lmb ON st.LAST_MODIFIED_BY=lmb.USER_ID
        LEFT JOIN vw_currency sc ON s.CURRENCY_ID=sc.CURRENCY_ID
        LEFT JOIN vw_budget b ON st.BUDGET_ID=b.BUDGET_ID
        LEFT JOIN vw_currency bc ON b.CURRENCY_ID=bc.CURRENCY_ID
        LEFT JOIN vw_funding_source fs ON st.FUNDING_SOURCE_ID=fs.FUNDING_SOURCE_ID 
        WHERE (@shipmentActive = FALSE OR st.ACTIVE)
    ) st  
    LEFT JOIN rm_shipment_trans_batch_info stbi ON st.SHIPMENT_TRANS_ID = stbi.SHIPMENT_TRANS_ID
    LEFT JOIN rm_program_planning_unit ppu ON st.PLANNING_UNIT_ID=ppu.PLANNING_UNIT_ID AND ppu.PROGRAM_ID=@programId
    LEFT JOIN rm_batch_info bi ON stbi.BATCH_ID=bi.BATCH_ID
    WHERE (@planningUnitActive = FALSE OR ppu.ACTIVE) AND (@useCutOff = FALSE OR (@useCutOff = TRUE AND COALESCE(st.RECEIVED_DATE, st.EXPECTED_DELIVERY_DATE)>=@cutOffDate))
    ORDER BY st.PLANNING_UNIT_ID, COALESCE(st.RECEIVED_DATE, st.EXPECTED_DELIVERY_DATE), bi.EXPIRY_DATE, bi.BATCH_ID; 
END$$

DELIMITER ;
;


CREATE DEFINER=`faspUser`@`localhost` PROCEDURE `create_budgets_for_program`(VAR_PROGRAM_ID INT, VAR_PROGRAM_TEMPLATE_ID INT, VAR_CREATED_BY INT, VAR_CREATED_DATE DATETIME, VAR_OFFSET_MONTHS INT)
BEGIN

    DECLARE VAR_FINISHED INTEGER DEFAULT 0;
    DECLARE VAR_OLD_BUDGET_ID INTEGER DEFAULT null;
    DECLARE VAR_NEW_BUDGET_ID INTEGER DEFAULT null;
    DECLARE VAR_NEW_BUDGET_CODE VARCHAR(30) DEFAULT null;
    DECLARE VAR_NEW_BUDGET_NAME VARCHAR(100) DEFAULT null;

    DEClARE curBudget CURSOR FOR 
        SELECT tb.OLD_BUDGET_ID, tb.NEW_BUDGET_ID, tb.NEW_BUDGET_CODE, tb.NEW_BUDGET_NAME FROM tmp_program_template_budget tb WHERE tb.PROGRAM_TEMPLATE_ID=VAR_PROGRAM_TEMPLATE_ID AND tb.PROGRAM_ID=VAR_PROGRAM_ID;
	
    DECLARE CONTINUE HANDLER 
        FOR NOT FOUND SET VAR_FINISHED = 1;
	
    SET @varProgramId = VAR_PROGRAM_ID;
    SET @varProgramTemplateId = VAR_PROGRAM_TEMPLATE_ID;
    SET @varUserId = VAR_CREATED_BY;
    SET @varCurTime = VAR_CREATED_DATE;
    SET @varOffsetMonths = VAR_OFFSET_MONTHS;
    
    OPEN curBudget;
    getBudgetList: LOOP
	FETCH curBudget INTO VAR_OLD_BUDGET_ID, VAR_NEW_BUDGET_ID, VAR_NEW_BUDGET_CODE, VAR_NEW_BUDGET_NAME;
	IF VAR_FINISHED = 1 THEN 
            LEAVE getBudgetList;
	END IF;

	INSERT INTO log VALUES (null, now(), CONCAT("Starting loop for ",VAR_OLD_BUDGET_ID)); 
        
        IF VAR_NEW_BUDGET_ID IS NULL THEN
            -- Create the Budget 
            INSERT INTO ap_label SELECT null, VAR_NEW_BUDGET_NAME, null, null, null, @varUserId, @varCurTime, @varUserId, @varCurTime, 14;
            SELECT LAST_INSERT_ID() INTO @varNewBudgetLabelId; 
        
            INSERT INTO log VALUES (null, now(), CONCAT("Label created ",@varNewBudgetLabelId));
        
            INSERT INTO rm_budget 
                SELECT 
                    null, VAR_NEW_BUDGET_CODE, b.REALM_ID, tfs.NEW_FUNDING_SOURCE_ID, @varNewBudgetLabelId, 
                    b.CURRENCY_ID, b.BUDGET_AMT, b.CONVERSION_RATE_TO_USD, DATE_ADD(b.START_DATE, INTERVAL @varOffsetMonths MONTH), DATE_ADD(b.STOP_DATE, INTERVAL @varOffsetMonths MONTH), b.NOTES, b.ACTIVE, @varUserId, @varCurTime, @varUserId, @varCurTime, b.BUDGET_ID
                FROM rm_budget b 
                LEFT JOIN tmp_program_template_funding_source tfs ON b.FUNDING_SOURCE_ID=tfs.OLD_FUNDING_SOURCE_ID AND tfs.PROGRAM_ID=@varProgramId
                WHERE b.BUDGET_ID=VAR_OLD_BUDGET_ID;
            SELECT LAST_INSERT_ID() INTO @varNewBudgetId; 
        
            INSERT INTO log VALUES (null, now(), CONCAT("Budget created ",@varNewBudgetId));
        
            INSERT INTO rm_budget_program VALUES (null, @varNewBudgetId, @varProgramId);
        
            INSERT INTO log VALUES (null, now(), CONCAT("Inserted into Budget-Program (",@varNewBudgetId,",",@varProgramId,")"));

            -- Update the tmp_program_template with the new BudgetId
            UPDATE tmp_program_template_budget tb SET tb.NEW_BUDGET_ID=@varNewBudgetId WHERE tb.OLD_BUDGET_ID=VAR_OLD_BUDGET_ID AND tb.PROGRAM_ID=@varProgramId;

            INSERT INTO log VALUES (null, now(), CONCAT("Updated the tmp_program_template_budget table with new BudgetId");
        ELSE
            INSERT INTO rm_budget_program VALUES (null, VAR_NEW_BUDGET_ID, @varProgramId);
            
            INSERT INTO log VALUES (null, now(), "Budget exists so only insering into Budget-Program");
            
            INSERT INTO log VALUES (null, now(), CONCAT("Inserted into Budget-Program (",VAR_NEW_BUDGET_ID,",",@varProgramId,")"));
        END IF;
    END LOOP getBudgetList;

END




-- #############################################################################
-- Run Once --
-- #############################################################################
INSERT INTO ap_label VALUES(null, 'TMP - Manage SupplyPlan Templates', null, null, null, 1, now(), 1, now(), 24);
SELECT LAST_INSERT_ID() into @labelId;
INSERT INTO us_business_function VALUES ('ROLE_BF_TEMPLATE_PROGRAM', @labelId, 1, now(), 1, now());
INSERT INTO us_role_business_function VALUES (null, 'ROLE_INTERNAL_USER', 'ROLE_BF_TEMPLATE_PROGRAM', 1, now(), 1, now());
INSERT INTO us_role_business_function VALUES (null, 'ROLE_REALM_ADMIN', 'ROLE_BF_TEMPLATE_PROGRAM', 1, now(), 1, now());
INSERT INTO `fasp`.`ap_security` (`METHOD`, `URL`, `BF`) VALUES ('1', '/api/loadTemplateProgram', 'ROLE_BF_TEMPLATE_PROGRAM');  
INSERT INTO `fasp`.`ap_security` (`METHOD`, `URL`, `BF`) VALUES ('1', '/api/templateProgram', 'ROLE_BF_TEMPLATE_PROGRAM');
INSERT INTO `fasp`.`ap_security` (`METHOD`, `URL`, `BF`) VALUES ('1', '/api/programTemplateData/programId/**', 'ROLE_BF_TEMPLATE_PROGRAM');
-- Part 2
DELETE s.* FROM `ap_security` s WHERE s.BF='ROLE_BF_TEMPLATE_PROGRAM';
INSERT INTO `fasp`.`ap_security` (`METHOD`, `URL`, `BF`) VALUES ('1', '/api/supplyPlanTemplate', 'ROLE_BF_TEMPLATE_PROGRAM');
INSERT INTO `fasp`.`ap_security` (`METHOD`, `URL`, `BF`) VALUES ('2', '/api/supplyPlanTemplate/clone', 'ROLE_BF_TEMPLATE_PROGRAM');
INSERT INTO `fasp`.`ap_security` (`METHOD`, `URL`, `BF`) VALUES ('1', '/api/supplyPlanTemplate/loadProgram', 'ROLE_BF_TEMPLATE_PROGRAM');
-- #############################################################################


-- #############################################################################
-- Template to Program
-- Run once scripts
-- #############################################################################

DROP TABLE IF EXISTS `tmp_program_template_health_area`;

DROP TABLE IF EXISTS `tmp_program_template_budget`;
CREATE TABLE `tmp_program_template_budget` (
  `PROGRAM_ID` int unsigned NOT NULL,
  `PROGRAM_TEMPLATE_ID` int unsigned NOT NULL,
  `OLD_BUDGET_ID` int unsigned NOT NULL,
  `NEW_BUDGET_ID` int unsigned DEFAULT NULL,
  `NEW_BUDGET_CODE` varchar(30) DEFAULT NULL,
  `NEW_BUDGET_NAME` varchar(100) DEFAULT NULL,
  `NEW_FUNDING_SOURCE_ID` int unsigned DEFAULT NULL,
  PRIMARY KEY (`PROGRAM_ID`,`OLD_BUDGET_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;  

ALTER TABLE `fasp`.`tmp_program_template_budget` DROP COLUMN `NEW_FUNDING_SOURCE_ID`;


DROP TABLE IF EXISTS `tmp_program_template_funding_source`;
CREATE TABLE `tmp_program_template_funding_source` (
  `PROGRAM_ID` int unsigned NOT NULL,
  `PROGRAM_TEMPLATE_ID` int unsigned NOT NULL,
  `OLD_FUNDING_SOURCE_ID` int unsigned NOT NULL,
  `NEW_FUNDING_SOURCE_ID` int unsigned NOT NULL,
  PRIMARY KEY (`PROGRAM_ID`,`OLD_FUNDING_SOURCE_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `tmp_program_template_procurement_agent`;
CREATE TABLE `tmp_program_template_procurement_agent` (
  `PROGRAM_ID` int unsigned NOT NULL,
  `PROGRAM_TEMPLATE_ID` int unsigned NOT NULL,
  `OLD_PROCUREMENT_AGENT_ID` int unsigned NOT NULL,
  `NEW_PROCUREMENT_AGENT_ID` int unsigned NOT NULL,
  PRIMARY KEY (`PROGRAM_ID`,`OLD_PROCUREMENT_AGENT_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `tmp_program_template_planning_unit`;
CREATE TABLE `tmp_program_template_planning_unit` (
  `PROGRAM_ID` int unsigned NOT NULL,
  `PROGRAM_TEMPLATE_ID` int unsigned NOT NULL,
  `OLD_PLANNING_UNIT_ID` int unsigned NOT NULL,
  `NEW_PLANNING_UNIT_ID` int unsigned NOT NULL,
  PRIMARY KEY (`PROGRAM_ID`,`OLD_PLANNING_UNIT_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `tmp_program_template_realm_country_planning_unit`;
CREATE TABLE `tmp_program_template_realm_country_planning_unit` (
  `PROGRAM_ID` int unsigned NOT NULL,
  `PROGRAM_TEMPLATE_ID` int unsigned NOT NULL,
  `OLD_PLANNING_UNIT_ID` int unsigned NOT NULL,
  `OLD_RCPU_ID` int unsigned NOT NULL,
  `NEW_RCPU_ID` int unsigned NULL,
  PRIMARY KEY (`PROGRAM_ID`,`OLD_PLANNING_UNIT_ID`,`OLD_RCPU_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

DROP TABLE IF EXISTS `tmp_program_template_realm_region`;
CREATE TABLE `tmp_program_template_region` (
  `PROGRAM_ID` int unsigned NOT NULL,
  `PROGRAM_TEMPLATE_ID` int unsigned NOT NULL,
  `OLD_REGION_ID` int unsigned NOT NULL,
  `NEW_REGION_ID` int unsigned NOT NULL,
  PRIMARY KEY (`PROGRAM_ID`,`OLD_REGION_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

ALTER TABLE `fasp`.`rm_batch_inventory` CHANGE COLUMN `TMP_ID` `TMP_ID` VARCHAR(20) NULL DEFAULT NULL ;

-- #############################################################################
