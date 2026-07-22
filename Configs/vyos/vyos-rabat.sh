#!/bin/bash
# =============================================================================
# VyOS-Rabat — Routeur WAN Agence Rabat
# Architecture : SD-WAN Hybride BMCE Bank of Africa — GNS3 Lab
# AS BGP      : 65101
# Rôle        : SPOKE — Transport multi-ISP + terminaison IPsec VTI
# =============================================================================

# -----------------------------------------------------------------------------
# ÉTAPE 1 — Interfaces physiques
# -----------------------------------------------------------------------------
configure

set system host-name 'VyOS-Rabat'

# eth0 : ISP Fibre via Cloud-Fibre (primaire)
set interfaces ethernet eth0 description 'TO-CLOUD-FIBRE'
set interfaces ethernet eth0 address '10.100.1.2/30'

# eth1 : ISP MPLS via Cloud-MPLS (secondaire)
set interfaces ethernet eth1 description 'TO-CLOUD-MPLS'
set interfaces ethernet eth1 address '10.200.1.2/30'

# eth2 : ISP 4G/LTE via Cloud-4G (tertiaire)
set interfaces ethernet eth2 description 'TO-CLOUD-LTE'
set interfaces ethernet eth2 address '10.40.1.2/30'

# eth3 : Transit vers Forti-Spoke-Rabat Port1
set interfaces ethernet eth3 description 'TO-FORTI-RABAT'
set interfaces ethernet eth3 address '10.20.1.1/30'

# Route par défaut via Fibre
set protocols static route 0.0.0.0/0 next-hop 10.100.1.1

commit && save
exit

# -----------------------------------------------------------------------------
# ÉTAPE 2 — Interfaces VTI
# -----------------------------------------------------------------------------
configure

set interfaces vti vti1 address '10.254.1.2/30'
set interfaces vti vti2 address '10.254.2.2/30'
set interfaces vti vti3 address '10.254.3.2/30'

commit && save

# -----------------------------------------------------------------------------
# ÉTAPE 3 — IPsec IKEv2 côté Rabat (respond)
# -----------------------------------------------------------------------------
configure

# Routes WAN HUB
set protocols static route 10.100.0.0/30 next-hop 10.100.1.1
set protocols static route 10.200.0.0/30 next-hop 10.200.1.1
set protocols static route 10.40.0.0/30  next-hop 10.40.1.1

# --- FIBRE ---
set vpn ipsec interface eth0
set vpn ipsec ike-group IKE-FIBRE key-exchange ikev2
set vpn ipsec ike-group IKE-FIBRE lifetime 28800
set vpn ipsec ike-group IKE-FIBRE proposal 10 encryption aes256
set vpn ipsec ike-group IKE-FIBRE proposal 10 hash sha256
set vpn ipsec ike-group IKE-FIBRE proposal 10 dh-group 14

set vpn ipsec esp-group ESP-FIBRE lifetime 3600
set vpn ipsec esp-group ESP-FIBRE proposal 10 encryption aes256
set vpn ipsec esp-group ESP-FIBRE proposal 10 hash sha256

set vpn ipsec site-to-site peer HUB-FIBRE authentication mode pre-shared-secret
set vpn ipsec site-to-site peer HUB-FIBRE authentication local-id  RABAT-FIBRE
set vpn ipsec site-to-site peer HUB-FIBRE authentication remote-id HUB-FIBRE
set vpn ipsec site-to-site peer HUB-FIBRE local-address  10.100.1.2
set vpn ipsec site-to-site peer HUB-FIBRE remote-address 10.100.0.2
set vpn ipsec site-to-site peer HUB-FIBRE ike-group IKE-FIBRE
set vpn ipsec site-to-site peer HUB-FIBRE default-esp-group ESP-FIBRE
set vpn ipsec site-to-site peer HUB-FIBRE connection-type respond
set vpn ipsec site-to-site peer HUB-FIBRE vti bind vti1

# --- MPLS ---
set vpn ipsec interface eth1
set vpn ipsec ike-group IKE-MPLS key-exchange ikev2
set vpn ipsec ike-group IKE-MPLS lifetime 28800
set vpn ipsec ike-group IKE-MPLS proposal 10 encryption aes256
set vpn ipsec ike-group IKE-MPLS proposal 10 hash sha256
set vpn ipsec ike-group IKE-MPLS proposal 10 dh-group 14

set vpn ipsec esp-group ESP-MPLS lifetime 3600
set vpn ipsec esp-group ESP-MPLS proposal 10 encryption aes256
set vpn ipsec esp-group ESP-MPLS proposal 10 hash sha256

set vpn ipsec site-to-site peer HUB-MPLS authentication mode pre-shared-secret
set vpn ipsec site-to-site peer HUB-MPLS authentication local-id  RABAT-MPLS
set vpn ipsec site-to-site peer HUB-MPLS authentication remote-id HUB-MPLS
set vpn ipsec site-to-site peer HUB-MPLS local-address  10.200.1.2
set vpn ipsec site-to-site peer HUB-MPLS remote-address 10.200.0.2
set vpn ipsec site-to-site peer HUB-MPLS ike-group IKE-MPLS
set vpn ipsec site-to-site peer HUB-MPLS default-esp-group ESP-MPLS
set vpn ipsec site-to-site peer HUB-MPLS connection-type respond
set vpn ipsec site-to-site peer HUB-MPLS vti bind vti2

# --- LTE ---
set vpn ipsec interface eth2
set vpn ipsec ike-group IKE-LTE key-exchange ikev2
set vpn ipsec ike-group IKE-LTE lifetime 28800
set vpn ipsec ike-group IKE-LTE proposal 10 encryption aes256
set vpn ipsec ike-group IKE-LTE proposal 10 hash sha256
set vpn ipsec ike-group IKE-LTE proposal 10 dh-group 14

set vpn ipsec esp-group ESP-LTE lifetime 3600
set vpn ipsec esp-group ESP-LTE proposal 10 encryption aes256
set vpn ipsec esp-group ESP-LTE proposal 10 hash sha256

set vpn ipsec site-to-site peer HUB-LTE authentication mode pre-shared-secret
set vpn ipsec site-to-site peer HUB-LTE authentication local-id  RABAT-LTE
set vpn ipsec site-to-site peer HUB-LTE authentication remote-id HUB-LTE
set vpn ipsec site-to-site peer HUB-LTE local-address  10.40.1.2
set vpn ipsec site-to-site peer HUB-LTE remote-address 10.40.0.2
set vpn ipsec site-to-site peer HUB-LTE ike-group IKE-LTE
set vpn ipsec site-to-site peer HUB-LTE default-esp-group ESP-LTE
set vpn ipsec site-to-site peer HUB-LTE connection-type respond
set vpn ipsec site-to-site peer HUB-LTE vti bind vti3

# PSK identiques au Hub
set vpn ipsec authentication psk BMCE-SDWAN id HUB-FIBRE
set vpn ipsec authentication psk BMCE-SDWAN id RABAT-FIBRE
set vpn ipsec authentication psk BMCE-SDWAN id HUB-MPLS
set vpn ipsec authentication psk BMCE-SDWAN id RABAT-MPLS
set vpn ipsec authentication psk BMCE-SDWAN id HUB-LTE
set vpn ipsec authentication psk BMCE-SDWAN id RABAT-LTE
set vpn ipsec authentication psk BMCE-SDWAN secret BMCE2026@

commit && save

# -----------------------------------------------------------------------------
# ÉTAPE 4 — BGP eBGP (AS 65101)
# -----------------------------------------------------------------------------
configure

set protocols bgp system-as 65101
set protocols bgp parameters router-id 10.254.1.2

set protocols bgp address-family ipv4-unicast network 192.168.1.0/24

set protocols bgp neighbor 10.254.1.1 remote-as 65000
set protocols bgp neighbor 10.254.1.1 update-source vti1
set protocols bgp neighbor 10.254.1.1 address-family ipv4-unicast

set protocols bgp neighbor 10.254.2.1 remote-as 65000
set protocols bgp neighbor 10.254.2.1 update-source vti2
set protocols bgp neighbor 10.254.2.1 address-family ipv4-unicast

set protocols bgp neighbor 10.254.3.1 remote-as 65000
set protocols bgp neighbor 10.254.3.1 update-source vti3
set protocols bgp neighbor 10.254.3.1 address-family ipv4-unicast

commit && save

# Route vers HUB management (indispensable pour FGFM)
configure
set protocols static route 192.168.100.0/24 next-hop 10.20.1.2
commit && save

# -----------------------------------------------------------------------------
# ÉTAPE 5 — BFD côté Rabat
# -----------------------------------------------------------------------------
configure

set protocols bgp neighbor 10.254.1.1 bfd
set protocols bgp neighbor 10.254.2.1 bfd
set protocols bgp neighbor 10.254.3.1 bfd

commit && save

# -----------------------------------------------------------------------------
# VÉRIFICATIONS
# -----------------------------------------------------------------------------
# show interfaces
# show vpn ipsec status
# run show ip bgp summary
# run show bfd peers
# run show ip route 192.168.100.0/24
