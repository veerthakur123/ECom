package com.ecom.crud.service;

import com.ecom.crud.model.Address;
import com.ecom.crud.repository.AddressRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
public class AddressService {

    private final AddressRepository addressRepository;

    public AddressService(AddressRepository addressRepository) {
        this.addressRepository = addressRepository;
    }

    public List<Address> findUserAddresses(Long userId) {
        return addressRepository.findByUserId(userId);
    }

    public Page<Address> findUserAddresses(Long userId, Pageable pageable) {
        return addressRepository.findByUserId(userId, pageable);
    }

    public Optional<Address> findById(Long addressId) {
        return addressRepository.findById(addressId);
    }

    public Optional<Address> findDefaultShippingAddress(Long userId) {
        return addressRepository.findByUserIdAndIsDefaultShipping(userId, true);
    }

    public Optional<Address> findDefaultBillingAddress(Long userId) {
        return addressRepository.findByUserIdAndIsDefaultBilling(userId, true);
    }

    @Transactional
    public Address saveAddress(Address address) {
        // If this address is set as default shipping, remove that flag from any other address
        if (address.isDefaultShipping()) {
            addressRepository.findByUserIdAndIsDefaultShipping(address.getUser().getId(), true)
                .ifPresent(existingDefault -> {
                    if (!existingDefault.getId().equals(address.getId())) {
                        existingDefault.setDefaultShipping(false);
                        addressRepository.save(existingDefault);
                    }
                });
        }

        // If this address is set as default billing, remove that flag from any other address
        if (address.isDefaultBilling()) {
            addressRepository.findByUserIdAndIsDefaultBilling(address.getUser().getId(), true)
                .ifPresent(existingDefault -> {
                    if (!existingDefault.getId().equals(address.getId())) {
                        existingDefault.setDefaultBilling(false);
                        addressRepository.save(existingDefault);
                    }
                });
        }

        return addressRepository.save(address);
    }

    @Transactional
    public void deleteAddress(Long addressId) {
        addressRepository.deleteById(addressId);
    }
}
