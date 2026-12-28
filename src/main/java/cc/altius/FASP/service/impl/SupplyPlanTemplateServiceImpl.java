/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package cc.altius.FASP.service.impl;

import cc.altius.FASP.dao.HealthAreaDao;
import cc.altius.FASP.dao.OrganisationDao;
import cc.altius.FASP.dao.ProcurementAgentDao;
import cc.altius.FASP.dao.ProgramCommonDao;
import cc.altius.FASP.dao.ProgramDao;
import cc.altius.FASP.dao.RealmCountryDao;
import cc.altius.FASP.dao.SupplyPlanTemplateDao;
import cc.altius.FASP.exception.AccessControlFailedException;
import cc.altius.FASP.framework.GlobalConstants;
import cc.altius.FASP.model.BasicUser;
import cc.altius.FASP.model.CustomUserDetails;
import cc.altius.FASP.model.DTO.TemplateToProgramDTO;
import cc.altius.FASP.model.DTO.TemplateToProgramFundingSourceDTO;
import cc.altius.FASP.model.DTO.TemplateToProgramProcurementAgentDTO;
import cc.altius.FASP.model.DTO.TemplateToProgramRegionDTO;
import cc.altius.FASP.model.Label;
import cc.altius.FASP.model.Program;
import cc.altius.FASP.model.ProgramInitialize;
import cc.altius.FASP.model.RealmCountry;
import cc.altius.FASP.model.Region;
import cc.altius.FASP.model.SimpleCodeObject;
import cc.altius.FASP.service.AclService;
import cc.altius.FASP.service.RealmCountryService;
import cc.altius.FASP.service.SupplyPlanTemplateService;
import java.util.LinkedList;
import java.util.List;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 *
 * @author akil
 */
@Service
public class SupplyPlanTemplateServiceImpl implements SupplyPlanTemplateService {

    @Autowired
    private ProgramCommonDao programCommonDao;
    @Autowired
    private ProgramDao programDao;
    @Autowired
    private SupplyPlanTemplateDao supplyPlanTemplateDao;
    @Autowired
    private RealmCountryService realmCountryService;
    @Autowired
    private HealthAreaDao healthAreaDao;
    @Autowired
    private OrganisationDao organisationDao;
    @Autowired
    private ProcurementAgentDao procurementAgentDao;
    @Autowired
    private RealmCountryDao realmCountryDao;
    @Autowired
    private AclService aclService;

    @Override
//    @Transactional
    public int cloneProgramFromSupplyPlanTemplate(TemplateToProgramDTO programDetails, CustomUserDetails curUser) throws AccessControlFailedException {
        if (programDetails.getRealmCountry() != null && programDetails.getRealmCountry().getRealmCountryId() != 0) {
            try {
                if (this.realmCountryDao.getRealmCountryById(programDetails.getRealmCountry().getRealmCountryId(), curUser) == null) {
                    throw new AccessControlFailedException();
                }
            } catch (EmptyResultDataAccessException e) {
                throw new AccessControlFailedException();
            }
        }
        for (int haId : programDetails.getHealthAreaIdList()) {
            if (haId != 0) {
                try {
                    this.healthAreaDao.getHealthAreaById(haId, curUser);
                } catch (EmptyResultDataAccessException e) {
                    throw new AccessControlFailedException();
                }
            }
        }
        if (programDetails.getOrganisationId() != 0) {
            try {
                this.organisationDao.getOrganisationById(programDetails.getOrganisationId(), curUser);
            } catch (EmptyResultDataAccessException e) {
                throw new AccessControlFailedException();
            }
        }
        programDetails.setRealmCountry(this.realmCountryService.getRealmCountryById(programDetails.getRealmCountry().getRealmCountryId(), curUser));
        if (this.aclService.userHasAccessToResources(
                curUser,
                programDetails.getRealmCountry().getRealm().getRealmId(),
                programDetails.getRealmCountry().getRealmCountryId(),
                programDetails.getHealthAreaIdList(),
                programDetails.getOrganisationId(),
                0,
                null,
                null)) {
            RealmCountry rc = this.realmCountryService.getRealmCountryById(programDetails.getRealmCountry().getRealmCountryId(), curUser);
            StringBuilder healthAreaCode = new StringBuilder();
            List<SimpleCodeObject> haList = new LinkedList<>();
            for (int haId : programDetails.getHealthAreaIdList()) {
                healthAreaCode.append(this.healthAreaDao.getHealthAreaById(haId, curUser).getHealthAreaCode() + "/");
                haList.add(new SimpleCodeObject(haId, null, null));
            }
            StringBuilder programCode = new StringBuilder(rc.getCountry().getCountryCode()).append("-").append(healthAreaCode.substring(0, healthAreaCode.length() - 1)).append("-").append(this.organisationDao.getOrganisationById(programDetails.getOrganisationId(), curUser).getOrganisationCode());
            if (programDetails.getProgramCode() != null && !programDetails.getProgramCode().isBlank()) {
                programCode.append("-").append(programDetails.getProgramCode());
            }
            programDetails.setProgramCode(programCode.toString());
            List<Region> regionList = new LinkedList<>();
            for (TemplateToProgramRegionDTO r : programDetails.getRegionList()) {
                regionList.add(new Region(r.getNewRegionId(), null));
            }
            List<Integer> fundingSourceList = new LinkedList<>();
            for (TemplateToProgramFundingSourceDTO fs : programDetails.getFundingSourceList()) {
                int idx = fundingSourceList.indexOf(fs.getNewFundingSourceId());
                if (idx == -1) {
                    fundingSourceList.add(fs.getNewFundingSourceId());
                }
            }
            List<Integer> procurementAgentList = new LinkedList<>();
            for (TemplateToProgramProcurementAgentDTO pa : programDetails.getProcurementAgentList()) {
                int idx = procurementAgentList.indexOf(pa.getNewProcurementAgentId());
                if (idx == -1) {
                    procurementAgentList.add(pa.getNewProcurementAgentId());
                }
            }
            Program p = this.programCommonDao.getFullProgramById(programDetails.getProgramTemplateId(), GlobalConstants.PROGRAM_TYPE_SUPPLY_PLAN_TEMPLATE, curUser);
            ProgramInitialize pi = new ProgramInitialize();
            pi.setProgramTypeId(GlobalConstants.PROGRAM_TYPE_SUPPLY_PLAN);
            pi.setProgramCode(programDetails.getProgramCode());
            pi.setLabel(new Label(null, programDetails.getProgramName(), null, null, null));
            pi.setRealmCountry(programDetails.getRealmCountry());
            pi.setOrganisation(new SimpleCodeObject(programDetails.getOrganisationId(), null, null));
            pi.setHealthAreaList(haList);
            pi.setRegionList(regionList);
            pi.setAirFreightPerc(p.getAirFreightPerc());
            pi.setActive(true);
            pi.setApprovedToShippedLeadTime(p.getApprovedToShippedLeadTime());
            pi.setArrivedToDeliveredLeadTime(p.getArrivedToDeliveredLeadTime());
            pi.setNoOfMonthsInFutureForBottomDashboard(p.getNoOfMonthsInFutureForBottomDashboard());
            pi.setNoOfMonthsInPastForBottomDashboard(p.getNoOfMonthsInPastForBottomDashboard());
            pi.setPlannedToSubmittedLeadTime(p.getPlannedToSubmittedLeadTime());
            pi.setProgramManager(new BasicUser(programDetails.getProgramManagerUserId(), null));
            pi.setRoadFreightPerc(p.getRoadFreightPerc());
            pi.setSeaFreightPerc(p.getSeaFreightPerc());
            pi.setShippedToArrivedByAirLeadTime(p.getShippedToArrivedByAirLeadTime());
            pi.setShippedToArrivedByRoadLeadTime(p.getShippedToArrivedByRoadLeadTime());
            pi.setShippedToArrivedBySeaLeadTime(p.getShippedToArrivedBySeaLeadTime());
            pi.setSubmittedToApprovedLeadTime(p.getSubmittedToApprovedLeadTime());
            pi.setFundingSources(fundingSourceList);
            pi.setProcurementAgents(procurementAgentList);
            int programId = this.programDao.addProgram(pi, rc.getRealm().getRealmId(), curUser);
            this.supplyPlanTemplateDao.cloneAllOtherSupplyPlanDataFromTemplateToProgram(programDetails, programId, curUser);
            return programId;
        } else {
            throw new AccessDeniedException("Access denied");
        }
    }

}
