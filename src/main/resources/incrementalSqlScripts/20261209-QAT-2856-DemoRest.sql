/* 
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Other/SQLTemplate.sql to edit this template
 */
/**
 * Author:  akil
 * Created: Dec 9, 2026
 */
SET SESSION group_concat_max_len = 1000000;
SET @programId = 2175; -- 2009
SELECT * FROM vw_program p where p.PROGRAM_ID=@programId;
SELECT * FROM rm_program_planning_unit ppu where ppu.PROGRAM_ID=@programTemplateId;
SET @versionId = 138; -- 56;
SET @programTemplateName = "Angola PRH - Template";
SET @programTemplateCode = "ANG-PRH-TMPL-02";
SET @programTemplateManagerUserId = 2;
SET @userId = 2;
SET @curTime = now();
SET @planningUnitIds = "1353,6460"; -- "2478,3066,6886";
SELECT p.REALM_COUNTRY_ID into @realmCountryId FROM vw_program p where p.PROGRAM_ID=@programId;
SELECT GROUP_CONCAT(rcpu.REALM_COUNTRY_PLANNING_UNIT_ID) INTO @realmCountryPlanningUnitIds FROM rm_realm_country_planning_unit rcpu WHERE FIND_IN_SET(rcpu.PLANNING_UNIT_ID, @planningUnitIds) AND rcpu.REALM_COUNTRY_ID=@realmCountryId;
SELECT @programId, @versionId, @programTemplateName, @programTemplateCode, @programTemplateManagerUserId, @userId, @curTime, @planningUnitIds, @realmCountryId, @realmCountryPlanningUnitIds;
-- Label
INSERT INTO ap_label VALUES (null, @programTemplateName, null, null, null, @userId, @curTime, @userId, @curTime, 18);
SELECT LAST_INSERT_ID() INTO @programTemplateLabelId;
-- Check
-- SELECT * FROM ap_label l where l.LABEL_ID = @programTemplateLabelId;
-- Program
INSERT INTO `rm_program`  
	(   
		`PROGRAM_ID`, `PROGRAM_CODE`, `REALM_ID`, `REALM_COUNTRY_ID`, `ORGANISATION_ID`,         
        `LABEL_ID`, `PROGRAM_MANAGER_USER_ID`, `PROGRAM_NOTES`, `AIR_FREIGHT_PERC`, `SEA_FREIGHT_PERC`,         
        `ROAD_FREIGHT_PERC`, `PLANNED_TO_SUBMITTED_LEAD_TIME`, `SUBMITTED_TO_APPROVED_LEAD_TIME`, `APPROVED_TO_SHIPPED_LEAD_TIME`, `SHIPPED_TO_ARRIVED_BY_AIR_LEAD_TIME`,         
        `SHIPPED_TO_ARRIVED_BY_SEA_LEAD_TIME`, `SHIPPED_TO_ARRIVED_BY_ROAD_LEAD_TIME`, `ARRIVED_TO_DELIVERED_LEAD_TIME`, `NO_OF_MONTHS_IN_PAST_FOR_BOTTOM_DASHBOARD`, `NO_OF_MONTHS_IN_FUTURE_FOR_BOTTOM_DASHBOARD`,         
        `CURRENT_VERSION_ID`, `ACTIVE`, `CREATED_BY`, `CREATED_DATE`, `LAST_MODIFIED_BY`,         
        `LAST_MODIFIED_DATE`, `PROGRAM_TYPE_ID` 
	) 
    SELECT   
		null, @programTemplateCode, p.REALM_ID, p.REALM_COUNTRY_ID, p.ORGANISATION_ID,      
        @programTemplateLabelId, @programTemplateManagerUserId, @programTemplateName, p.AIR_FREIGHT_PERC, p.SEA_FREIGHT_PERC,      
        p.ROAD_FREIGHT_PERC, p.PLANNED_TO_SUBMITTED_LEAD_TIME, p.SUBMITTED_TO_APPROVED_LEAD_TIME, p.APPROVED_TO_SHIPPED_LEAD_TIME, p.SHIPPED_TO_ARRIVED_BY_AIR_LEAD_TIME,      
        p.SHIPPED_TO_ARRIVED_BY_SEA_LEAD_TIME, p.SHIPPED_TO_ARRIVED_BY_ROAD_LEAD_TIME, p.ARRIVED_TO_DELIVERED_LEAD_TIME, p.NO_OF_MONTHS_IN_PAST_FOR_BOTTOM_DASHBOARD, p.NO_OF_MONTHS_IN_FUTURE_FOR_BOTTOM_DASHBOARD,      
        1, 1, @userId, @curTime, @userId,      
        @curTime, 3 
	FROM rm_program p 
    where p.PROGRAM_ID=@programId;
SELECT LAST_INSERT_ID() INTO @programTemplateId;
-- Check
-- SELECT * FROM vw_template_program p WHERE p.PROGRAM_ID=@programTemplateId;


INSERT INTO rm_program_health_area SELECT null, @programTemplateId, pha.HEALTH_AREA_ID FROM rm_program_health_area pha where pha.PROGRAM_ID=@programId;
INSERT INTO rm_program_funding_source SELECT @programTemplateId, pfs.FUNDING_SOURCE_ID, @userId, @curTime FROM rm_program_funding_source pfs WHERE pfs.PROGRAM_ID=@programId;
INSERT INTO rm_program_procurement_agent SELECT @programTemplateId, pfs.PROCUREMENT_AGENT_ID, @userId, @curTime FROM rm_program_procurement_agent pfs WHERE pfs.PROGRAM_ID=@programId;
INSERT INTO rm_program_region SELECT null, @programTemplateId, pr.REGION_ID, 1, @userId, @curTime, @userId, @curTime FROM rm_program_region pr where pr.PROGRAM_ID=@programId;

-- ProgramPlanningUnit
INSERT INTO rm_program_planning_unit 
SELECT 
	null, @programTemplateId, ppu.PLANNING_UNIT_ID, ppu.REORDER_FREQUENCY_IN_MONTHS, ppu.MIN_MONTHS_OF_STOCK,
    ppu.LOCAL_PROCUREMENT_LEAD_TIME, ppu.SHELF_LIFE, ppu.CATALOG_PRICE, ppu.MONTHS_IN_FUTURE_FOR_AMC,
    ppu.MONTHS_IN_PAST_FOR_AMC, ppu.PLAN_BASED_ON, ppu.MIN_QTY, ppu.DISTRIBUTION_LEAD_TIME, ppu.FORECAST_ERROR_THRESHOLD, 
    ppu.NOTES, ppu.ACTIVE, @userId, @curTime, @userId,
    @curTime
FROM rm_program_planning_unit ppu where ppu.PROGRAM_ID=@programId AND FIND_IN_SET(ppu.PLANNING_UNIT_ID, @planningUnitIds);

-- ProgramPlanningUnitProcurementAgent
INSERT INTO rm_program_planning_unit_procurement_agent
SELECT 
	null, @programTemplateId, ppupa.PLANNING_UNIT_ID, ppupa.PROCUREMENT_AGENT_ID, ppupa.PRICE,
    ppupa.SEA_FREIGHT_PERC, ppupa.AIR_FREIGHT_PERC, ppupa.ROAD_FREIGHT_PERC, ppupa.PLANNED_TO_SUBMITTED_LEAD_TIME, ppupa.SUBMITTED_TO_APPROVED_LEAD_TIME, 
    ppupa.APPROVED_TO_SHIPPED_LEAD_TIME, ppupa.SHIPPED_TO_ARRIVED_BY_AIR_LEAD_TIME, ppupa.SHIPPED_TO_ARRIVED_BY_SEA_LEAD_TIME, ppupa.SHIPPED_TO_ARRIVED_BY_ROAD_LEAD_TIME, ppupa.ARRIVED_TO_DELIVERED_LEAD_TIME, 
    ppupa.LOCAL_PROCUREMENT_LEAD_TIME, ppupa.ACTIVE, @userId, @curTime, @userId, 
    @curTime
FROM rm_program_planning_unit_procurement_agent ppupa WHERE ppupa.PROGRAM_ID=@programId AND FIND_IN_SET(ppupa.PLANNING_UNIT_ID, @planningUnitIds);


-- ProgramVersion
INSERT INTO rm_program_version 
SELECT 
	null, @programTemplateId, 1, pv.VERSION_STATUS_ID, pv.VERSION_STATUS_ID, 
    'Initial import', @userId, @curTime, @userId, @curTime, 
    0, pv.FORECAST_START_DATE, pv.FORECAST_STOP_DATE, pv.DAYS_IN_MONTH, pv.FREIGHT_PERC, 
    pv.FORECAST_THRESHOLD_HIGH_PERC, pv.FORECAST_THRESHOLD_LOW_PERC, pv.VERSION_READY
 FROM rm_program_version pv WHERE pv.PROGRAM_ID=@programId AND pv.VERSION_ID=@versionId;

-- ProgramVerionTrans
INSERT INTO rm_program_version_trans SELECT null, pv.PROGRAM_VERSION_ID, pv.VERSION_TYPE_ID, pv.VERSION_STATUS_ID, 'First import', @userId, @curTime FROM rm_program_version pv WHERE pv.PROGRAM_ID=@programTemplateId;


-- Batches
SELECT group_concat(DISTINCT b2.BATCH_ID) into @usedBatchIds 
    FROM (
		SELECT ctbi.BATCH_ID
		FROM rm_consumption c 
		LEFT JOIN rm_consumption_trans ct ON c.CONSUMPTION_ID=ct.CONSUMPTION_ID
		LEFT JOIN rm_consumption_trans_batch_info ctbi ON ct.CONSUMPTION_TRANS_ID=ctbi.CONSUMPTION_TRANS_ID
		WHERE c.PROGRAM_ID=@programId AND FIND_IN_SET(ct.PLANNING_UNIT_ID, @planningUnitIds)
		UNION
		SELECT ctbi.BATCH_ID
		FROM rm_inventory c 
		LEFT JOIN rm_inventory_trans ct ON c.INVENTORY_ID=ct.INVENTORY_ID
		LEFT JOIN rm_inventory_trans_batch_info ctbi ON ct.INVENTORY_TRANS_ID=ctbi.INVENTORY_TRANS_ID
		WHERE c.PROGRAM_ID=@programId AND FIND_IN_SET(ct.REALM_COUNTRY_PLANNING_UNIT_ID, @realmCountryPlanningUnitIds)
		UNION
		SELECT ctbi.BATCH_ID
		FROM rm_shipment c 
		LEFT JOIN rm_shipment_trans ct ON c.SHIPMENT_ID=ct.SHIPMENT_ID
		LEFT JOIN rm_shipment_trans_batch_info ctbi ON ct.SHIPMENT_TRANS_ID=ctbi.SHIPMENT_TRANS_ID
		WHERE c.PROGRAM_ID=@programId AND FIND_IN_SET(ct.PLANNING_UNIT_ID, @planningUnitIds)
		UNION
		SELECT bt.BATCH_ID FROM rm_batch_inventory bi LEFT JOIN rm_batch_inventory_trans bt ON bi.BATCH_INVENTORY_ID=bt.BATCH_INVENTORY_ID where bi.PROGRAM_ID=@programId AND FIND_IN_SET(bi.PLANNING_UNIT_ID, @planningUnitIds)
		UNION 
		SELECT spbq.BATCH_ID FROM rm_supply_plan_batch_qty spbq WHERE spbq.PROGRAM_ID=@programId and spbq.VERSION_ID=@versionId and FIND_IN_SET(spbq.PLANNING_UNIT_ID, @planningUnitIds)
	) as b2 
WHERE b2.BATCH_ID IS NOT NULL;

INSERT INTO rm_batch_info 
SELECT null, @programTemplateId, b.PLANNING_UNIT_ID, IF(b.AUTO_GENERATED, REPLACE(b.BATCH_NO, CONCAT("QAT",LPAD(@programId,6,"0")), CONCAT("QAT",LPAD(@programTemplateId,6,"0"))), b.BATCH_NO), b.EXPIRY_DATE, @curTime, b.BATCH_ID, b.AUTO_GENERATED 
FROM rm_batch_info b where b.PROGRAM_ID=@programId AND FIND_IN_SET(b.PLANNING_UNIT_ID, @planningUnitIds) AND FIND_IN_SET(b.BATCH_ID, @usedBatchIds);

-- One time
-- ALTER TABLE `fasp`.`rm_consumption` CHANGE COLUMN `TMP_ID` `TMP_ID` VARCHAR(20) NULL DEFAULT NULL ;
-- ALTER TABLE `fasp`.`rm_inventory` CHANGE COLUMN `TMP_ID` `TMP_ID` VARCHAR(20) NULL DEFAULT NULL ;
-- ALTER TABLE `fasp`.`rm_shipment` CHANGE COLUMN `TMP_ID` `TMP_ID` VARCHAR(20) NULL DEFAULT NULL ;
-- ALTER TABLE `fasp`.`rm_budget` ADD COLUMN `TMP_ID` INT UNSIGNED NULL AFTER `LAST_MODIFIED_DATE`;


-- Budgets
-- Still need to insert and update the new LabelIds for the Budgets

INSERT INTO rm_budget_program 
SELECT null, bp.BUDGET_ID, @programTemplateId FROM rm_budget_program bp WHERE bp.PROGRAM_ID=@programId;

-- Consumption
INSERT INTO rm_consumption 
SELECT null, @programTemplateId, @userId, @curTime, @userId, @curTime, 1, CONCAT(c.CONSUMPTION_ID,"~",MAX(ct.VERSION_ID))		
FROM rm_consumption c 
LEFT JOIN rm_consumption_trans ct ON c.CONSUMPTION_ID=ct.CONSUMPTION_ID 
WHERE 
	ct.VERSION_ID<=@versionId 
	AND c.PROGRAM_ID=@programId 
    AND FIND_IN_SET(ct.PLANNING_UNIT_ID, @planningUnitIds)
GROUP BY ct.CONSUMPTION_ID;

-- Consumption Trans
INSERT INTO rm_consumption_trans 
SELECT 
	null, c.CONSUMPTION_ID, ct.REGION_ID, ct.PLANNING_UNIT_ID, ct.CONSUMPTION_DATE, 
    ct.REALM_COUNTRY_PLANNING_UNIT_ID, ct.ACTUAL_FLAG, ct.CONSUMPTION_QTY, ct.CONSUMPTION_RCPU_QTY, ct.DAYS_OF_STOCK_OUT, 
    ct.DATA_SOURCE_ID, ct.NOTES, ct.ACTIVE, @userId, @curTime, 
    c.MAX_VERSION_ID
FROM rm_consumption c 
LEFT JOIN rm_consumption_trans ct ON ct.CONSUMPTION_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND ct.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1)
WHERE c.PROGRAM_ID=@programTemplateId;

-- Consumption Trans Batch Info
INSERT INTO rm_consumption_trans_batch_info
SELECT null, ct.CONSUMPTION_TRANS_ID, b.BATCH_ID, ctbi.CONSUMPTION_QTY 
FROM rm_consumption c 
LEFT JOIN rm_consumption_trans cto ON cto.CONSUMPTION_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND cto.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1)
LEFT JOIN rm_consumption_trans ct ON ct.CONSUMPTION_ID=c.CONSUMPTION_ID
LEFT JOIN rm_consumption_trans_batch_info ctbi ON cto.CONSUMPTION_TRANS_ID=ctbi.CONSUMPTION_TRANS_ID
LEFT JOIN rm_batch_info b ON b.PROGRAM_ID=@programTemplateId AND b.TMP_ID=ctbi.BATCH_ID
WHERE c.PROGRAM_ID=@programTemplateId 
AND ctbi.CONSUMPTION_TRANS_BATCH_INFO_ID is not null;

-- Inventory
INSERT INTO rm_inventory
SELECT null, @programTemplateId, @userId, @curTime, @userId, @curTime, 1, CONCAT(i.INVENTORY_ID,"~",MAX(it.VERSION_ID))		
FROM rm_inventory i
LEFT JOIN rm_inventory_trans it ON i.INVENTORY_ID=it.INVENTORY_ID 
WHERE 
	it.VERSION_ID<=@versionId 
	AND i.PROGRAM_ID=@programId 
    AND FIND_IN_SET(it.REALM_COUNTRY_PLANNING_UNIT_ID, @realmCountryPlanningUnitIds)
GROUP BY it.INVENTORY_ID;

-- Inventory Trans
INSERT INTO rm_inventory_trans 
SELECT 
	null, i.INVENTORY_ID, it.INVENTORY_DATE, it.REGION_ID, it.REALM_COUNTRY_PLANNING_UNIT_ID, 
    it.ACTUAL_QTY, it.ADJUSTMENT_QTY, it.DATA_SOURCE_ID, it.NOTES, it.ACTIVE, 
    it.ADD_NEW_BATCH, @userId, @curTime, i.MAX_VERSION_ID
FROM rm_inventory i 
LEFT JOIN rm_inventory_trans it ON it.INVENTORY_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND it.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1)
WHERE i.PROGRAM_ID=@programTemplateId;

-- Inventory Trans Batch Info
INSERT INTO rm_inventory_trans_batch_info
SELECT null, it.INVENTORY_TRANS_ID, b.BATCH_ID, itbi.ACTUAL_QTY, itbi.ADJUSTMENT_QTY
FROM rm_inventory i 
LEFT JOIN rm_inventory_trans ito ON ito.INVENTORY_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND ito.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1)
LEFT JOIN rm_inventory_trans it ON it.INVENTORY_ID=i.INVENTORY_ID
LEFT JOIN rm_inventory_trans_batch_info itbi ON ito.INVENTORY_TRANS_ID=itbi.INVENTORY_TRANS_ID
LEFT JOIN rm_batch_info b ON b.PROGRAM_ID=@programTemplateId AND b.TMP_ID=itbi.BATCH_ID
WHERE i.PROGRAM_ID=@programTemplateId 
AND itbi.INVENTORY_TRANS_BATCH_INFO_ID is not null;

-- Batch Inventory 
INSERT INTO rm_batch_inventory
SELECT null, @programTemplateId, bi.PLANNING_UNIT_ID, bi.INVENTORY_DATE, 1, @curTime, @userId, @curTime, @userId, bi.BATCH_INVENTORY_ID FROM (SELECT bt.BATCH_INVENTORY_ID, MAX(bt.VERSION_ID) MAX_VERSION_ID FROM rm_batch_inventory bi LEFT JOIN rm_batch_inventory_trans bt ON bi.BATCH_INVENTORY_ID=bt.BATCH_INVENTORY_ID WHERE (@versionId=-1 OR bt.VERSION_ID<=@versionId) AND bi.PROGRAM_ID=@programId AND FIND_IN_SET(bi.PLANNING_UNIT_ID, @planningUnitIds) GROUP BY bt.BATCH_INVENTORY_ID) tb
LEFT JOIN rm_batch_inventory bi ON tb.BATCH_INVENTORY_ID=bi.BATCH_INVENTORY_ID
;

INSERT INTO rm_batch_inventory_trans
SELECT null, bi2.BATCH_INVENTORY_ID, b.BATCH_ID, bt.QTY, @userId, @curTime, bt.ACTIVE, 1 
FROM (SELECT bt.BATCH_INVENTORY_ID, MAX(bt.VERSION_ID) MAX_VERSION_ID FROM rm_batch_inventory bi LEFT JOIN rm_batch_inventory_trans bt ON bi.BATCH_INVENTORY_ID=bt.BATCH_INVENTORY_ID WHERE (@versionId=-1 OR bt.VERSION_ID<=@versionId) AND bi.PROGRAM_ID=@programId AND FIND_IN_SET(bi.PLANNING_UNIT_ID, @planningUnitIds) GROUP BY bt.BATCH_INVENTORY_ID) tb
LEFT JOIN rm_batch_inventory bi ON tb.BATCH_INVENTORY_ID=bi.BATCH_INVENTORY_ID
LEFT JOIN rm_batch_inventory bi2 ON bi.BATCH_INVENTORY_ID=bi2.TMP_ID
LEFT JOIN rm_batch_inventory_trans bt ON tb.BATCH_INVENTORY_ID=bt.BATCH_INVENTORY_ID AND tb.MAX_VERSION_ID=bt.VERSION_ID
LEFT JOIN rm_batch_info b ON b.TMP_ID=bt.BATCH_ID;

-- Shipment
-- Make sure that there are no Parent Shipments
INSERT INTO rm_shipment
SELECT null, @programTemplateId, s.SUGGESTED_QTY, s.CURRENCY_ID, s.CONVERSION_RATE_TO_USD, s.PARENT_SHIPMENT_ID, @userId, @curTime, @userId, @curTime, 1, CONCAT(s.SHIPMENT_ID,"~",MAX(st.VERSION_ID))		
FROM rm_shipment s
LEFT JOIN rm_shipment_trans st ON s.SHIPMENT_ID=st.SHIPMENT_ID 
WHERE 
	st.VERSION_ID<=@versionId 
	AND s.PROGRAM_ID=@programId 
    AND FIND_IN_SET(st.PLANNING_UNIT_ID, @planningUnitIds)
GROUP BY st.SHIPMENT_ID;

-- Shipment Trans
INSERT INTO rm_shipment_trans 
SELECT 
	null, s.SHIPMENT_ID, st.PLANNING_UNIT_ID, st.REALM_COUNTRY_PLANNING_UNIT_ID, st.PROCUREMENT_AGENT_ID,
    st.FUNDING_SOURCE_ID, b.BUDGET_ID, st.EXPECTED_DELIVERY_DATE, st.PROCUREMENT_UNIT_ID, st.SUPPLIER_ID, 
    st.SHIPMENT_QTY, st.SHIPMENT_RCPU_QTY, st.RATE, st.PRODUCT_COST, st.SHIPMENT_MODE, 
    st.FREIGHT_COST, st.PLANNED_DATE, st.SUBMITTED_DATE, st.APPROVED_DATE, st.SHIPPED_DATE, 
    st.ARRIVED_DATE, st.RECEIVED_DATE, st.SHIPMENT_STATUS_ID, st.NOTES, 0, 
    st.ORDER_NO, st.PRIME_LINE_NO, st.ACCOUNT_FLAG, st.EMERGENCY_ORDER, st.LOCAL_PROCUREMENT, 
    @userId, st.DATA_SOURCE_ID, @curTime, s.MAX_VERSION_ID, st.ACTIVE, 
    null, st.AUTO_GENERATED_FREIGHT
FROM rm_shipment s 
LEFT JOIN rm_shipment_trans st ON st.SHIPMENT_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND st.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1)
LEFT JOIN rm_budget b ON st.BUDGET_ID=b.BUDGET_ID
WHERE s.PROGRAM_ID=@programTemplateId;
SELECT * FROM rm_shipment s LEFT JOIN rm_shipment_trans st ON s.SHIPMENT_ID=st.SHIPMENT_ID WHERE s.PROGRAM_ID=@programTemplateId;

-- Shipment Trans Batch Info
INSERT INTO rm_shipment_trans_batch_info
SELECT null, st.SHIPMENT_TRANS_ID, b.BATCH_ID, stbi.BATCH_SHIPMENT_QTY
FROM rm_shipment s
LEFT JOIN rm_shipment_trans sto ON sto.SHIPMENT_ID=SUBSTRING_INDEX(TMP_ID, '~', 1) AND sto.VERSION_ID=SUBSTRING_INDEX(TMP_ID, '~', -1)
LEFT JOIN rm_shipment_trans st ON st.SHIPMENT_ID=s.SHIPMENT_ID
LEFT JOIN rm_shipment_trans_batch_info stbi ON sto.SHIPMENT_TRANS_ID=stbi.SHIPMENT_TRANS_ID
LEFT JOIN rm_batch_info b ON b.PROGRAM_ID=@programTemplateId AND b.TMP_ID=stbi.BATCH_ID
WHERE s.PROGRAM_ID=@programTemplateId 
AND stbi.SHIPMENT_TRANS_BATCH_INFO_ID is not null;

INSERT INTO rm_supply_plan_batch_qty 
SELECT 
	null, @programTemplateId, 1, spbq.PLANNING_UNIT_ID, spbq.TRANS_DATE, 
    b.BATCH_ID, spbq.EXPIRY_DATE, spbq.ACTUAL_CONSUMPTION_QTY, spbq.ACTUAL, spbq.SHIPMENT_QTY,
    spbq.SHIPMENT_QTY_WPS, spbq.SHIPMENT_QTY_WTBDPS, spbq.ADJUSTMENT_MULTIPLIED_QTY, spbq.STOCK_MULTIPLIED_QTY,
    spbq.ALL_REGIONS_REPORTED_STOCK, spbq.USE_ADJUSTMENT, spbq.OPENING_BALANCE, spbq.OPENING_BALANCE_WPS, spbq.OPENING_BALANCE_WTBDPS,
    spbq.EXPIRED_STOCK, spbq.EXPIRED_STOCK_WPS, spbq.EXPIRED_STOCK_WTBDPS, spbq.CALCULATED_CONSUMPTION, spbq.CALCULATED_CONSUMPTION_WPS, 
    spbq.CALCULATED_CONSUMPTION_WTBDPS, spbq.CLOSING_BALANCE, spbq.CLOSING_BALANCE_WPS, spbq.CLOSING_BALANCE_WTBDPS
FROM rm_supply_plan_batch_qty spbq 
LEFT JOIN rm_batch_info b ON spbq.BATCH_ID=b.TMP_ID AND b.PROGRAM_ID=@programTemplateId
WHERE spbq.PROGRAM_ID=@programId and spbq.VERSION_ID=@versionId and FIND_IN_SET(spbq.PLANNING_UNIT_ID,@planningUnitIds);


INSERT INTO rm_supply_plan_amc
SELECT 
	null, @programTemplateId, 1, spa.PLANNING_UNIT_ID, spa.TRANS_DATE,
    spa.AMC, spa.AMC_COUNT, spa.MOS, spa.MOS_WPS, spa.MOS_WTBDPS,
    spa.MIN_STOCK_QTY, spa.MIN_STOCK_MOS, spa.MAX_STOCK_QTY, spa.MAX_STOCK_MOS, spa.OPENING_BALANCE,
    spa.OPENING_BALANCE_WPS, spa.OPENING_BALANCE_WTBDPS, spa.MANUAL_PLANNED_SHIPMENT_QTY, spa.MANUAL_PLANNED_SHIPMENT_WTBD_QTY, spa.MANUAL_SUBMITTED_SHIPMENT_QTY,
    spa.MANUAL_APPROVED_SHIPMENT_QTY, spa.MANUAL_SHIPPED_SHIPMENT_QTY, spa.MANUAL_RECEIVED_SHIPMENT_QTY, spa.MANUAL_ONHOLD_SHIPMENT_QTY, spa.ERP_PLANNED_SHIPMENT_QTY,
    spa.ERP_PLANNED_SHIPMENT_WTBD_QTY, spa.ERP_SUBMITTED_SHIPMENT_QTY, spa.ERP_APPROVED_SHIPMENT_QTY, spa.ERP_SHIPPED_SHIPMENT_QTY, spa.ERP_RECEIVED_SHIPMENT_QTY, 
    spa.ERP_ONHOLD_SHIPMENT_QTY, spa.SHIPMENT_QTY, spa.FORECASTED_CONSUMPTION_QTY, spa.ACTUAL_CONSUMPTION_QTY, spa.ADJUSTED_CONSUMPTION_QTY, 
    spa.ACTUAL, spa.ADJUSTMENT_MULTIPLIED_QTY, spa.STOCK_MULTIPLIED_QTY, spa.REGION_COUNT, spa.REGION_COUNT_FOR_STOCK, 
    spa.EXPIRED_STOCK, spa.EXPIRED_STOCK_WPS, spa.EXPIRED_STOCK_WTBDPS, spa.CLOSING_BALANCE, spa.CLOSING_BALANCE_WPS,
    spa.CLOSING_BALANCE_WTBDPS, spa.UNMET_DEMAND, spa.UNMET_DEMAND_WPS, spa.UNMET_DEMAND_WTBDPS, spa.NATIONAL_ADJUSTMENT,
    spa.NATIONAL_ADJUSTMENT_WPS, spa.NATIONAL_ADJUSTMENT_WTBDPS
FROM rm_supply_plan_amc spa
WHERE spa.PROGRAM_ID=@programId and spa.VERSION_ID=@versionId and FIND_IN_SET(spa.PLANNING_UNIT_ID,@planningUnitIds);
SET SESSION group_concat_max_len = 1024;
