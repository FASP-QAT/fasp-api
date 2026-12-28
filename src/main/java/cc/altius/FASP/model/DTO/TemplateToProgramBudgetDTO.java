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
public class TemplateToProgramBudgetDTO implements Serializable {

    private int oldBudgetId;
    private Integer newBudgetId;
    private String newBudgetCode;
    private String newBudgetName;

    public int getOldBudgetId() {
        return oldBudgetId;
    }

    public void setOldBudgetId(int oldBudgetId) {
        this.oldBudgetId = oldBudgetId;
    }

    public Integer getNewBudgetId() {
        return newBudgetId;
    }

    public void setNewBudgetId(Integer newBudgetId) {
        this.newBudgetId = newBudgetId;
    }

    public String getNewBudgetCode() {
        return newBudgetCode;
    }

    public void setNewBudgetCode(String newBudgetCode) {
        this.newBudgetCode = newBudgetCode;
    }

    public String getNewBudgetName() {
        return newBudgetName;
    }

    public void setNewBudgetName(String newBudgetName) {
        this.newBudgetName = newBudgetName;
    }

}
