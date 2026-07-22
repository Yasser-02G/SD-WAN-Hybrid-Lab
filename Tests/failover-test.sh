#!/bin/bash
# =============================================================================
# Tests de Failover & Vérification — SD-WAN Hybride BMCE Bank
# Exécuter sur VyOS-Hub sauf indication contraire
# =============================================================================

# ---------------------------------------------------------------------------
# 1. VÉRIFICATION ÉTAT INITIAL
# ---------------------------------------------------------------------------
echo "=== État BGP ==="
run show ip bgp summary

echo "=== Tables de routage ==="
run show ip route 192.168.1.0/24
run show ip route 192.168.2.0/24

echo "=== État BFD ==="
run show bfd peers
# Attendu :
# Peer         State   Interface
# 10.254.1.2   Up      vti1   ← Fibre Rabat
# 10.254.2.2   Up      vti2   ← MPLS  Rabat
# 10.254.3.2   Up      vti3   ← LTE   Rabat

echo "=== IPsec status ==="
run show vpn ipsec status

# ---------------------------------------------------------------------------
# 2. TEST FAILOVER — Coupure Fibre → basculement MPLS
# ---------------------------------------------------------------------------
echo ""
echo "=== TEST FAILOVER Fibre → MPLS ==="
echo "Lancement ping continu depuis Hub..."
# (Ouvrir un second terminal sur Hub et lancer :)
# ping 192.168.1.1

# Supprimer le tunnel Fibre (simulation coupure ISP)
configure
delete vpn ipsec site-to-site peer RABAT-FIBRE
commit && save

echo "Tunnel Fibre supprimé — observer le basculement..."
echo "Sans BFD : ~3-10 sec | Avec BFD : ~150-500 ms"

sleep 5
run show ip route 192.168.1.0/24
# Meilleur chemin attendu : 10.254.2.2 (MPLS)

# ---------------------------------------------------------------------------
# 3. FAILBACK — Rétablissement Fibre
# ---------------------------------------------------------------------------
echo ""
echo "=== FAILBACK — Rétablissement Fibre ==="
configure
# Recréer le tunnel Fibre (copier depuis vyos-hub.sh section FIBRE)
set vpn ipsec interface eth1
set vpn ipsec site-to-site peer RABAT-FIBRE authentication mode pre-shared-secret
set vpn ipsec site-to-site peer RABAT-FIBRE authentication local-id  HUB-FIBRE
set vpn ipsec site-to-site peer RABAT-FIBRE authentication remote-id RABAT-FIBRE
set vpn ipsec site-to-site peer RABAT-FIBRE local-address  10.100.0.2
set vpn ipsec site-to-site peer RABAT-FIBRE remote-address 10.100.1.2
set vpn ipsec site-to-site peer RABAT-FIBRE ike-group IKE-FIBRE
set vpn ipsec site-to-site peer RABAT-FIBRE default-esp-group ESP-FIBRE
set vpn ipsec site-to-site peer RABAT-FIBRE connection-type initiate
set vpn ipsec site-to-site peer RABAT-FIBRE vti bind vti1
commit && save

sleep 5
run show ip route 192.168.1.0/24
# Meilleur chemin attendu : 10.254.1.2 (Fibre — poids 300)

# ---------------------------------------------------------------------------
# 4. TEST LATENCE tc/netem — Vérifier simulation ISP
# ---------------------------------------------------------------------------
echo ""
echo "=== Latence mesurée par lien ==="
# Sur VyOS-Hub :
ping -c 5 10.100.0.1   # Fibre → ~5 ms
ping -c 5 10.200.0.1   # MPLS  → ~15 ms
ping -c 5 10.40.0.1    # LTE   → ~50 ms

# ---------------------------------------------------------------------------
# 5. CONNECTIVITÉ END-TO-END — Hub LAN <-> Rabat LAN
# ---------------------------------------------------------------------------
echo ""
echo "=== Ping End-to-End (FortiGate Hub → FortiGate Rabat) ==="
# Sur Forti-Hub :
# execute ping-options source 192.168.100.1
# execute ping 192.168.1.1

# Sur Forti-Spoke-Rabat :
# execute ping-options source 192.168.1.1
# execute ping 192.168.100.1

# ---------------------------------------------------------------------------
# 6. VÉRIFICATION FortiManager
# ---------------------------------------------------------------------------
echo ""
echo "=== FortiManager — Managed Devices ==="
# Sur Forti-Hub / Spoke :
# diagnose sys central-mgmt status
# Attendu : "connection status: up"
