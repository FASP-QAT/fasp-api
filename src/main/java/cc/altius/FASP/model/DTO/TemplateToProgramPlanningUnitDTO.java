/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package cc.altius.FASP.model.DTO;

import java.io.Serializable;

/**
 *
 * @author akil
 */
public class TemplateToProgramPlanningUnitDTO implements Serializable {

    private int oldPlanningUnitId;
    private int newPlanningUnitId;

    public int getOldPlanningUnitId() {
        return oldPlanningUnitId;
    }

    public void setOldPlanningUnitId(int oldPlanningUnitId) {
        this.oldPlanningUnitId = oldPlanningUnitId;
    }

    public int getNewPlanningUnitId() {
        return newPlanningUnitId;
    }

    public void setNewPlanningUnitId(int newPlanningUnitId) {
        this.newPlanningUnitId = newPlanningUnitId;
    }

}
