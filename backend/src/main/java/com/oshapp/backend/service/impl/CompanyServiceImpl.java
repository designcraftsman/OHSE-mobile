package com.oshapp.backend.service.impl;

import com.oshapp.backend.model.Company;
import com.oshapp.backend.repository.CompanyRepository;
import com.oshapp.backend.service.CompanyService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
@RequiredArgsConstructor
public class CompanyServiceImpl implements CompanyService {

    private final CompanyRepository companyRepository;

    @Override
    public Optional<Company> getCompanyProfile() {
        // Assuming a single company profile, we fetch the first one.
        return companyRepository.findAll().stream().findFirst();
    }

    @Override
    public Company updateCompanyProfile(Company companyDetails) {
        Company company = companyRepository.findAll().stream().findFirst()
                .orElse(new Company()); // Create new if it doesn't exist

        company.setName(companyDetails.getName());
        company.setAddress(companyDetails.getAddress());
        company.setPhoneNumber(companyDetails.getPhoneNumber());
        company.setEmail(companyDetails.getEmail());
        company.setWebsite(companyDetails.getWebsite());
        company.setLogoUrl(companyDetails.getLogoUrl());

        return companyRepository.save(company);
    }
}

