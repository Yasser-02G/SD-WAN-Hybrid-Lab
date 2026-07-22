#!/bin/bash
# =============================================================================
# VyOS-Hub — Concentrateur de Transport SD-WAN
# Architecture : SD-WAN Hybride BMCE Bank of Africa — GNS3 Lab
# AS BGP      : 65000
# Rôle        : HUB multi-ISP (Fibre + MPLS + LTE) + terminaison IPsec VTI
# =============================================================================

# -----------------------------------------------------------------------------
# ÉTAPE 1 — Interfaces physiques
# -----------------------------------------------------------------------------
configure

set system host-name 'VyOS-Hub'

# eth0 : Transit vers Forti-Hub Port2
set interfaces ethernet eth0 description 'TO-FORTI-HUB'
set interfaces ethernet eth0 address '172.16.0.1/30'

# eth1 : ISP Fibre via Cloud-Fibre (primaire)
set interfaces ethernet eth1 description 'TO-CLOUD-FIBRE'
set interfaces ethernet eth1 address '10.100.0.2/30'

# eth2 : ISP MPLS via Cloud-MPLS (secondaire)
set interfaces ethernet eth2 description 'TO-CLOUD-MPLS'
set interfaces ethernet eth2 address '10.200.0.2/30'

# eth3 : ISP 4G/LTE via Cloud-4G (tertiaire)
set interfaces ethernet eth3 description 'TO-CLOUD-4G'
set interfaces ethernet eth3 address '10.40.0.2/30'

# Route par défaut via Fibre (primaire)
set protocols static route 0.0.0.0/0 next-hop 10.100.0.1

# Route vers réseau management HUB (clé pour BGP)
set protocols static route 192.168.100.0/24 next-hop 172.16.0.2

commit && save
exit

# -----------------------------------------------------------------------------
# ÉTAPE 2 — Interfaces VTI (Virtual Tunnel Interface) — Hub côté
# vti1 = Fibre  | vti2 = MPLS  | vti3 = LTE
# -----------------------------------------------------------------------------
configure

set interfaces vti vti1 address '10.254.1.1/30'
set interfaces vti vti2 address '10.254.2.1/30'
set interfaces vti vti3 address '10.254.3.1/30'

commit && save

# -----------------------------------------------------------------------------
# ÉTAPE 3 — IPsec IKEv2 — Tunnel Fibre (Hub <-> Rabat)
# -----------------------------------------------------------------------------
configure

# Routes WAN
set protocols static route 10.100.1.0/30 next-hop 10.100.0.1
set protocols static route 10.200.1.0/30 next-hop 10.200.0.1
set protocols static route 10.40.1.0/30  next-hop 10.40.0.1

# --- FIBRE ---
set vpn ipsec interface eth1
set vpn ipsec ike-group IKE-FIBRE key-exchange ikev2
set vpn ipsec ike-group IKE-FIBRE lifetime 28800
set vpn ipsec ike-group IKE-FIBRE proposal 10 encryption aes256
set vpn ipsec ike-group IKE-FIBRE proposal 10 hash sha256
set vpn ipsec ike-group IKE-FIBRE proposal 10 dh-group 14

set vpn ipsec esp-group ESP-FIBRE lifetime 3600
set vpn ipsec esp-group ESP-FIBRE proposal 10 encryption aes256
set vpn ipsec esp-group ESP-FIBRE proposal 10 hash sha256

set vpn ipsec site-to-site peer RABAT-FIBRE authentication mode pre-shared-secret
set vpn ipsec site-to-site peer RABAT-FIBRE authentication local-id  HUB-FIBRE
set vpn ipsec site-to-site peer RABAT-FIBRE authentication remote-id RABAT-FIBRE
set vpn ipsec site-to-site peer RABAT-FIBRE local-address  10.100.0.2
set vpn ipsec site-to-site peer RABAT-FIBRE remote-address 10.100.1.2
set vpn ipsec site-to-site peer RABAT-FIBRE ike-group IKE-FIBRE
set vpn ipsec site-to-site peer RABAT-FIBRE default-esp-group ESP-FIBRE
set vpn ipsec site-to-site peer RABAT-FIBRE connection-type initiate
set vpn ipsec site-to-site peer RABAT-FIBRE vti bind vti1

# --- MPLS ---
set vpn ipsec interface eth2
set vpn ipsec ike-group IKE-MPLS key-exchange ikev2
set vpn ipsec ike-group IKE-MPLS lifetime 28800
set vpn ipsec ike-group IKE-MPLS proposal 10 encryption aes256
set vpn ipsec ike-group IKE-MPLS proposal 10 hash sha256
set vpn ipsec ike-group IKE-MPLS proposal 10 dh-group 14

set vpn ipsec esp-group ESP-MPLS lifetime 3600
set vpn ipsec esp-group ESP-MPLS proposal 10 encryption aes256
set vpn ipsec esp-group ESP-MPLS proposal 10 hash sha256

set vpn ipsec site-to-site peer RABAT-MPLS authentication mode pre-shared-secret
set vpn ipsec site-to-site peer RABAT-MPLS authentication local-id  HUB-MPLS
set vpn ipsec site-to-site peer RABAT-MPLS authentication remote-id RABAT-MPLS
set vpn ipsec site-to-site peer RABAT-MPLS local-address  10.200.0.2
set vpn ipsec site-to-site peer RABAT-MPLS remote-address 10.200.1.2
set vpn ipsec site-to-site peer RABAT-MPLS ike-group IKE-MPLS
set vpn ipsec site-to-site peer RABAT-MPLS default-esp-group ESP-MPLS
set vpn ipsec site-to-site peer RABAT-MPLS connection-type initiate
set vpn ipsec site-to-site peer RABAT-MPLS vti bind vti2

# --- LTE ---
set vpn ipsec interface eth3
set vpn ipsec ike-group IKE-LTE key-exchange ikev2
set vpn ipsec ike-group IKE-LTE lifetime 28800
set vpn ipsec ike-group IKE-LTE proposal 10 encryption aes256
set vpn ipsec ike-group IKE-LTE proposal 10 hash sha256
set vpn ipsec ike-group IKE-LTE proposal 10 dh-group 14

set vpn ipsec esp-group ESP-LTE lifetime 3600
set vpn ipsec esp-group ESP-LTE proposal 10 encryption aes256
set vpn ipsec esp-group ESP-LTE proposal 10 hash sha256

set vpn ipsec site-to-site peer RABAT-LTE authentication mode pre-shared-secret
set vpn ipsec site-to-site peer RABAT-LTE authentication local-id  HUB-LTE
set vpn ipsec site-to-site peer RABAT-LTE authentication remote-id RABAT-LTE
set vpn ipsec site-to-site peer RABAT-LTE local-address  10.40.0.2
set vpn ipsec site-to-site peer RABAT-LTE remote-address 10.40.1.2
set vpn ipsec site-to-site peer RABAT-LTE ike-group IKE-LTE
set vpn ipsec site-to-site peer RABAT-LTE default-esp-group ESP-LTE
set vpn ipsec site-to-site peer RABAT-LTE connection-type initiate
set vpn ipsec site-to-site peer RABAT-LTE vti bind vti3

# PSK partagé pour tous les tunnels
set vpn ipsec authentication psk BMCE-SDWAN id HUB-FIBRE
set vpn ipsec authentication psk BMCE-SDWAN id RABAT-FIBRE
set vpn ipsec authentication psk BMCE-SDWAN id HUB-MPLS
set vpn ipsec authentication psk BMCE-SDWAN id RABAT-MPLS
set vpn ipsec authentication psk BMCE-SDWAN id HUB-LTE
set vpn ipsec authentication psk BMCE-SDWAN id RABAT-LTE
set vpn ipsec authentication psk BMCE-SDWAN secret BMCE2026@

commit && save

# -----------------------------------------------------------------------------
# ÉTAPE 4 — BGP eBGP multi-transport avec priorités (route-map)
# AS 65000 (HUB) <-> AS 65101 (RABAT) via vti1/vti2/vti3
# -----------------------------------------------------------------------------
configure

set protocols bgp system-as 65000
set protocols bgp parameters router-id 10.254.1.1

# Réseau LAN HUB annoncé
set protocols bgp address-family ipv4-unicast network 192.168.100.0/24

# Voisins BGP via VTI
set protocols bgp neighbor 10.254.1.2 remote-as 65101
set protocols bgp neighbor 10.254.1.2 update-source vti1
set protocols bgp neighbor 10.254.1.2 address-family ipv4-unicast

set protocols bgp neighbor 10.254.2.2 remote-as 65101
set protocols bgp neighbor 10.254.2.2 update-source vti2
set protocols bgp neighbor 10.254.2.2 address-family ipv4-unicast

set protocols bgp neighbor 10.254.3.2 remote-as 65101
set protocols bgp neighbor 10.254.3.2 update-source vti3
set protocols bgp neighbor 10.254.3.2 address-family ipv4-unicast

# Route-maps : poids Fibre > MPLS > LTE
set policy route-map PREF-FIBRE rule 10 action permit
set policy route-map PREF-FIBRE rule 10 set weight 300

set policy route-map PREF-MPLS rule 10 action permit
set policy route-map PREF-MPLS rule 10 set weight 200

set policy route-map PREF-LTE rule 10 action permit
set policy route-map PREF-LTE rule 10 set weight 100

set protocols bgp neighbor 10.254.1.2 address-family ipv4-unicast route-map import PREF-FIBRE
set protocols bgp neighbor 10.254.2.2 address-family ipv4-unicast route-map import PREF-MPLS
set protocols bgp neighbor 10.254.3.2 address-family ipv4-unicast route-map import PREF-LTE

commit && save

# -----------------------------------------------------------------------------
# ÉTAPE 5 — BFD (Bidirectional Forwarding Detection) — failover < 500 ms
# -----------------------------------------------------------------------------
configure

set protocols bgp neighbor 10.254.1.2 bfd
set protocols bgp neighbor 10.254.2.2 bfd
set protocols bgp neighbor 10.254.3.2 bfd

commit && save

# -----------------------------------------------------------------------------
# VÉRIFICATIONS
# -----------------------------------------------------------------------------
# show interfaces
# show vpn ipsec status
# run show ip bgp summary
# run show bfd peers
# run show ip route 192.168.1.0/24
