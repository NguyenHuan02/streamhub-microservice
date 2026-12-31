package com.ecomer.usermanagement.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AgentHierarchyDTO implements Serializable {
    private static final long serialVersionUID = 1L;

    private UserDTO mainAgent;
    private Long propertyId;
    private String propertyName;
    @Builder.Default
    private List<UserDTO> staffMembers = new ArrayList<>();
    private Integer staffCount;

    public Integer getStaffCount() {
        return staffMembers != null ? staffMembers.size() : 0;
    }
}
