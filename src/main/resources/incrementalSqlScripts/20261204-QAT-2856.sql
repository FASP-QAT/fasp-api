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

