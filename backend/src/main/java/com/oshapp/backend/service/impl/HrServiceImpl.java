package com.oshapp.backend.service.impl;

import com.oshapp.backend.dto.MedicalCertificateDTO;
import com.oshapp.backend.dto.WorkAccidentDTO;
import com.oshapp.backend.repository.SickLeaveCertificateRepository;
import com.oshapp.backend.repository.WorkAccidentRepository;
import com.oshapp.backend.service.HrService;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class HrServiceImpl implements HrService {

    private final SickLeaveCertificateRepository sickLeaveCertificateRepository;
    private final WorkAccidentRepository workAccidentRepository;

    public List<MedicalCertificateDTO> getAllMedicalCertificates() {
        return sickLeaveCertificateRepository.findAll().stream()
                .map(MedicalCertificateDTO::new)
                .collect(Collectors.toList());
    }

    public List<WorkAccidentDTO> getAllWorkAccidents() {
        return workAccidentRepository.findAll().stream()
                .map(WorkAccidentDTO::new)
                .collect(Collectors.toList());
    }

    public void requestMandatoryVisits(List<Long> employeeIds, String visitType) {
        // This is a simplified implementation.
        // A real implementation would involve creating appointments, sending notifications, etc.
        System.out.println("Requesting mandatory visits of type " + visitType + " for employees: " + employeeIds);
    }
}
