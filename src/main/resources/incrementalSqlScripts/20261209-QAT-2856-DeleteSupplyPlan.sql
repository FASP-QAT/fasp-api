/* 
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Other/SQLTemplate.sql to edit this template
 */
/**
 * Author:  akil
 * Created: Dec 9, 2026
 */

-- Delete a Program
-- SELECT * FROM vw_template_program;
SELECT * FROM rm_program p where p.CREATED_DATE>='2026-12-20';
SET @programId = 3293;
SET SESSION group_concat_max_len = 1000000;
DELETE FROM rm_program_region pr where pr.PROGRAM_ID=@programId;
DELETE FROM rm_program_health_area p where p.PROGRAM_ID=@programId;
DELETE FROM rm_program_funding_source p where p.PROGRAM_ID=@programId;
DELETE FROM rm_program_procurement_agent p where p.PROGRAM_ID=@programId;
DELETE FROM rm_program_planning_unit_procurement_agent p where p.PROGRAM_ID=@programId;
DELETE FROM rm_program_planning_unit p where p.PROGRAM_ID=@programId;
DELETE ctbi.* FROM rm_consumption c LEFT JOIN rm_consumption_trans ct ON c.CONSUMPTION_ID=ct.CONSUMPTION_ID LEFT JOIN rm_consumption_trans_batch_info ctbi ON ct.CONSUMPTION_TRANS_ID=ctbi.CONSUMPTION_TRANS_ID where c.PROGRAM_ID=@programId;
DELETE ct.* FROM rm_consumption c LEFT JOIN rm_consumption_trans ct ON c.CONSUMPTION_ID=ct.CONSUMPTION_ID where c.PROGRAM_ID=@programId;
DELETE c.* FROM rm_consumption c where c.PROGRAM_ID=@programId;
DELETE ctbi.* FROM rm_inventory c LEFT JOIN rm_inventory_trans ct ON c.INVENTORY_ID=ct.INVENTORY_ID LEFT JOIN rm_inventory_trans_batch_info ctbi ON ct.INVENTORY_TRANS_ID=ctbi.INVENTORY_TRANS_ID where c.PROGRAM_ID=@programId;
DELETE ct.* FROM rm_inventory c LEFT JOIN rm_inventory_trans ct ON c.INVENTORY_ID=ct.INVENTORY_ID where c.PROGRAM_ID=@programId;
DELETE c.* FROM rm_inventory c where c.PROGRAM_ID=@programId;
DELETE st.* FROM rm_shipment_linking s LEFT JOIN rm_shipment_linking_trans st ON s.SHIPMENT_LINKING_ID=st.SHIPMENT_LINKING_ID WHERE s.PROGRAM_ID=@programId;
DELETE s.* FROM rm_shipment_linking s WHERE s.PROGRAM_ID=@programId;
DELETE ctbi.* FROM rm_shipment c LEFT JOIN rm_shipment_trans ct ON c.SHIPMENT_ID=ct.SHIPMENT_ID LEFT JOIN rm_shipment_trans_batch_info ctbi ON ct.SHIPMENT_TRANS_ID=ctbi.SHIPMENT_TRANS_ID where c.PROGRAM_ID=@programId;
DELETE ct.* FROM rm_shipment c LEFT JOIN rm_shipment_trans ct ON c.SHIPMENT_ID=ct.SHIPMENT_ID where c.PROGRAM_ID=@programId;
DELETE c.* FROM rm_shipment c where c.PROGRAM_ID=@programId;
DELETE spbq.* FROM rm_supply_plan_batch_qty spbq WHERE spbq.PROGRAM_ID=@programId;
DELETE sp.* FROM rm_supply_plan_amc sp WHERE sp.PROGRAM_ID=@programId;
DELETE bt.* FROM rm_batch_inventory_trans bt LEFT JOIN rm_batch_info bi ON bt.BATCH_ID=bi.BATCH_ID WHERE bi.PROGRAM_ID=@programId;
DELETE b.* FROM rm_batch_inventory b WHERE b.PROGRAM_ID=@programId;
DELETE bi.* FROM rm_batch_info bi where bi.PROGRAM_ID=@programId;
SELECT p.REALM_COUNTRY_ID into @rcId FROM rm_program p where p.PROGRAM_ID=@programId;
DELETE l.* FROM rm_realm_country_planning_unit rcpu LEFT JOIN ap_label l ON rcpu.LABEL_ID=l.LABEL_ID WHERE rcpu.REALM_COUNTRY_ID=@rcId AND rcpu.SKU_CODE LIKE CONCAT(@programId,"-%");
DELETE rcpu.* FROM rm_realm_country_planning_unit rcpu WHERE rcpu.REALM_COUNTRY_ID=@rcId AND rcpu.SKU_CODE LIKE CONCAT(@programId,"-%");
DELETE pvt.* FROM rm_program_version pv LEFT JOIN rm_program_version_trans pvt ON pv.PROGRAM_VERSION_ID=pvt.PROGRAM_VERSION_ID where pv.PROGRAM_ID=@programId;
DELETE pv.* FROM rm_program_version pv where pv.PROGRAM_ID=@programId;

SELECT GROUP_CONCAT(bp.BUDGET_ID) INTO @budgetList FROM rm_budget_program bp where bp.PROGRAM_ID=@programId;
DELETE bp.* FROM rm_budget_program bp where bp.PROGRAM_ID=@programId;
SELECT GROUP_CONCAT(b1.BUDGET_ID) INTO @deleteBudgetList FROM (SELECT b.BUDGET_ID FROM rm_budget b LEFT JOIN rm_budget_program bp ON b.BUDGET_ID=bp.BUDGET_ID WHERE FIND_IN_SET(b.BUDGET_ID, @budgetList) GROUP BY b.BUDGET_ID having count(bp.BUDGET_ID)=0) b1;
SELECT GROUP_CONCAT(l.LABEL_ID) INTO @deleteLabelIds FROM rm_budget b LEFT JOIN ap_label l ON b.LABEL_ID=l.LABEL_ID WHERE FIND_IN_SET(b.BUDGET_ID, @deleteBudgetList);
DELETE b.* FROM rm_budget b WHERE FIND_IN_SET(b.BUDGET_ID, @deleteBudgetList);
DELETE l.* FROM ap_label l WHERE FIND_IN_SET(l.LABEL_ID, @deleteLabelIds);


DELETE eum.* FROM rm_equivalency_unit_mapping eum WHERE eum.PROGRAM_ID=@progarmId;
DELETE im.* FROM rm_integration_manual im WHERE im.PROGRAM_ID=@programId;
DELETE im.* FROM rm_integration_program im WHERE im.PROGRAM_ID=@programId;
DELETE im.* FROM rm_integration_program_completed im WHERE im.PROGRAM_ID=@programId;
DELETE im.* FROM rm_integration_program_history im WHERE im.PROGRAM_ID=@programId;
DELETE pt.* FROM rm_problem_report p LEFT JOIN rm_problem_report_trans pt ON p.PROBLEM_REPORT_ID=pt.PROBLEM_REPORT_ID where p.PROGRAM_ID=@programId;
DELETE p.* FROM rm_problem_report p where p.PROGRAM_ID=@programId;
SELECT p.LABEL_ID into @deleteLabelIds FROM rm_program p where p.PROGRAM_ID=@programId;
DELETE p.* FROM rm_program p where p.PROGRAM_ID=@programId;
DELETE l.* FROM ap_label l WHERE FIND_IN_SET(l.LABEL_ID, @deleteLabelIds);

SET SESSION group_concat_max_len = 1024;