/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package cc.altius.FASP.model.DTO;

import cc.altius.FASP.model.RealmCountry;
import java.io.Serializable;
import java.util.List;

/**
 *
 * @author akil
 */
public class TemplateToProgramDTO implements Serializable {

    private int programTemplateId;
    private RealmCountry realmCountry;
    private String programName;
    private String programCode;
    private int programManagerUserId;
    private int organisationId;
    private List<TemplateToProgramRegionDTO> regionList;
    private List<Integer> healthAreaIdList;
    private List<TemplateToProgramPlanningUnitDTO> planningUnitList;
    private List<TemplateToProgramRealmCountryPlanningUnitDTO> realmCountryPlanningUnitList;
    private List<TemplateToProgramFundingSourceDTO> fundingSourceList;
    private List<TemplateToProgramProcurementAgentDTO> procurementAgentList;
    private List<TemplateToProgramBudgetDTO> budgetList;
    private int offsetMonths;

    public int getProgramTemplateId() {
        return programTemplateId;
    }

    public void setProgramTemplateId(int programTemplateId) {
        this.programTemplateId = programTemplateId;
    }

    public RealmCountry getRealmCountry() {
        return realmCountry;
    }

    public void setRealmCountry(RealmCountry realmCountry) {
        this.realmCountry = realmCountry;
    }

    public String getProgramName() {
        return programName;
    }

    public void setProgramName(String programName) {
        this.programName = programName;
    }

    public String getProgramCode() {
        return programCode;
    }

    public void setProgramCode(String programCode) {
        this.programCode = programCode;
    }

    public int getProgramManagerUserId() {
        return programManagerUserId;
    }

    public void setProgramManagerUserId(int programManagerUserId) {
        this.programManagerUserId = programManagerUserId;
    }

    public List<TemplateToProgramRegionDTO> getRegionList() {
        return regionList;
    }

    public void setRegionList(List<TemplateToProgramRegionDTO> regionList) {
        this.regionList = regionList;
    }

    public int getOrganisationId() {
        return organisationId;
    }

    public void setOrganisationId(int organisationId) {
        this.organisationId = organisationId;
    }

    public List<Integer> getHealthAreaIdList() {
        return healthAreaIdList;
    }

    public void setHealthAreaIdList(List<Integer> healthAreaIdList) {
        this.healthAreaIdList = healthAreaIdList;
    }

    public List<TemplateToProgramPlanningUnitDTO> getPlanningUnitList() {
        return planningUnitList;
    }

    public void setPlanningUnitList(List<TemplateToProgramPlanningUnitDTO> planningUnitList) {
        this.planningUnitList = planningUnitList;
    }

    public List<TemplateToProgramRealmCountryPlanningUnitDTO> getRealmCountryPlanningUnitList() {
        return realmCountryPlanningUnitList;
    }

    public void setRealmCountryPlanningUnitList(List<TemplateToProgramRealmCountryPlanningUnitDTO> realmCountryPlanningUnitList) {
        this.realmCountryPlanningUnitList = realmCountryPlanningUnitList;
    }

    public List<TemplateToProgramFundingSourceDTO> getFundingSourceList() {
        return fundingSourceList;
    }

    public void setFundingSourceList(List<TemplateToProgramFundingSourceDTO> fundingSourceList) {
        this.fundingSourceList = fundingSourceList;
    }

    public List<TemplateToProgramProcurementAgentDTO> getProcurementAgentList() {
        return procurementAgentList;
    }

    public void setProcurementAgentList(List<TemplateToProgramProcurementAgentDTO> procurementAgentList) {
        this.procurementAgentList = procurementAgentList;
    }

    public List<TemplateToProgramBudgetDTO> getBudgetList() {
        return budgetList;
    }

    public void setBudgetList(List<TemplateToProgramBudgetDTO> budgetList) {
        this.budgetList = budgetList;
    }

    public int getOffsetMonths() {
        return offsetMonths;
    }

    public void setOffsetMonths(int offsetMonths) {
        this.offsetMonths = offsetMonths;
    }

}
