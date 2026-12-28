/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Interface.java to edit this template
 */
package cc.altius.FASP.dao;

import cc.altius.FASP.model.CustomUserDetails;
import cc.altius.FASP.model.DTO.TemplateToProgramDTO;

/**
 *
 * @author akil
 */
public interface SupplyPlanTemplateDao {

    public int cloneProgramFromSupplyPlanTemplate(TemplateToProgramDTO programDetails, CustomUserDetails curUser);
    
    public int cloneAllOtherSupplyPlanDataFromTemplateToProgram(TemplateToProgramDTO programDetails, int programId, CustomUserDetails curUser);
}
