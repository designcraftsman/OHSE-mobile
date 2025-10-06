package com.oshapp.backend.service;

import com.oshapp.backend.dto.MedicalCertificateDTO;
import com.oshapp.backend.dto.WorkAccidentDTO;

import java.util.List;

public interface HrService {

    List<MedicalCertificateDTO> getAllMedicalCertificates();
    List<WorkAccidentDTO> getAllWorkAccidents();
    void requestMandatoryVisits(List<Long> employeeIds, String visitType);
}
