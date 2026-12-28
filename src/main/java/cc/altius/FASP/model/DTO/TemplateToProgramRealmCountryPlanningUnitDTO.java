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
public class TemplateToProgramRealmCountryPlanningUnitDTO implements Serializable {

    private int oldPlanningUnitId;
    private int oldRcpuId;
    private Integer newRcpuId;

    public int getOldPlanningUnitId() {
        return oldPlanningUnitId;
    }

    public void setOldPlanningUnitId(int oldPlanningUnitId) {
        this.oldPlanningUnitId = oldPlanningUnitId;
    }

    public int getOldRcpuId() {
        return oldRcpuId;
    }

    public void setOldRcpuId(int oldRcpuId) {
        this.oldRcpuId = oldRcpuId;
    }

    public Integer getNewRcpuId() {
        return newRcpuId;
    }

    public void setNewRcpuId(Integer newRcpuId) {
        this.newRcpuId = newRcpuId;
    }

}
