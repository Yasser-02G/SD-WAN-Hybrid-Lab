#!/bin/bash
# =============================================================================
# ISP / Cloud Routers — Simulation qualité de lien (tc/netem)
# Cloud-Fibre  : 5 ms  ± 1 ms  — loss 0.1%
# Cloud-MPLS   : 15 ms ± 3 ms  — loss 0.5%
# Cloud-4G     : 50 ms ± 20 ms — loss 2%   (distribution normale)
# =============================================================================

# =============================================================================
# CLOUD-FIBRE
# =============================================================================
configure
set system host-name 'Cloud-Fibre'
set interfaces ethernet eth0 description 'TO-HUB'
set interfaces ethernet eth0 address '10.100.0.1/30'
set interfaces ethernet eth1 description 'TO-RABAT'
set interfaces ethernet eth1 address '10.100.1.1/30'
set interfaces ethernet eth2 description 'TO-AGADIR'
set interfaces ethernet eth2 address '10.100.2.1/30'
commit && save
exit

# Simulation latence Fibre : 5 ms ± 1 ms, perte 0.1%
sudo bash
for i in eth0 eth1 eth2; do
  sudo tc qdisc add dev $i root netem delay 5ms 1ms loss 0.1%
done
sudo tc qdisc show | grep netem


# =============================================================================
# CLOUD-MPLS
# =============================================================================
configure
set system host-name 'Cloud-MPLS'
set interfaces ethernet eth0 description 'TO-HUB'
set interfaces ethernet eth0 address '10.200.0.1/30'
set interfaces ethernet eth1 description 'TO-RABAT'
set interfaces ethernet eth1 address '10.200.1.1/30'
set interfaces ethernet eth2 description 'TO-AGADIR'
set interfaces ethernet eth2 address '10.200.2.1/30'
commit && save
exit

# Simulation latence MPLS : 15 ms ± 3 ms, perte 0.5%
sudo bash
for i in eth0 eth1 eth2; do
  sudo tc qdisc add dev $i root netem delay 15ms 3ms loss 0.5%
done


# =============================================================================
# CLOUD-4G
# =============================================================================
configure
set system host-name 'Cloud-4G'
set interfaces ethernet eth0 description 'TO-HUB'
set interfaces ethernet eth0 address '10.40.0.1/30'
set interfaces ethernet eth1 description 'TO-RABAT'
set interfaces ethernet eth1 address '10.40.1.1/30'
set interfaces ethernet eth2 description 'TO-AGADIR'
set interfaces ethernet eth2 address '10.40.2.1/30'
commit && save
exit

# Simulation 4G/LTE : 50 ms ± 20 ms, distribution normale, 2% perte, 0.1% corruption
sudo bash
for i in eth0 eth1 eth2; do
  sudo tc qdisc add dev $i root netem \
    delay 50ms 20ms distribution normal loss 2% corrupt 0.1%
done

# Vérification sur chaque routeur Cloud
# sudo tc qdisc show | grep netem
