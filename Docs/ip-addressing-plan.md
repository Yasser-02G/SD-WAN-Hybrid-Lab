# IP Addressing Plan — SD-WAN Hybrid Lab BMCE Bank of Africa

## Physical Interfaces

| Device            | Interface | Description       | IP Address       |
|-------------------|-----------|-------------------|-----------------|
| VyOS-Hub          | eth0      | TO-FORTI-HUB      | 172.16.0.1/30   |
| VyOS-Hub          | eth1      | TO-CLOUD-FIBRE    | 10.100.0.2/30   |
| VyOS-Hub          | eth2      | TO-CLOUD-MPLS     | 10.200.0.2/30   |
| VyOS-Hub          | eth3      | TO-CLOUD-4G       | 10.40.0.2/30    |
| Forti-Hub         | port1     | LAN-MGMT          | 192.168.100.1/24|
| Forti-Hub         | port2     | TO-VYOS           | 172.16.0.2/30   |
| Cloud-Fibre       | eth0      | TO-HUB            | 10.100.0.1/30   |
| Cloud-Fibre       | eth1      | TO-RABAT          | 10.100.1.1/30   |
| Cloud-Fibre       | eth2      | TO-AGADIR         | 10.100.2.1/30   |
| Cloud-MPLS        | eth0      | TO-HUB            | 10.200.0.1/30   |
| Cloud-MPLS        | eth1      | TO-RABAT          | 10.200.1.1/30   |
| Cloud-MPLS        | eth2      | TO-AGADIR         | 10.200.2.1/30   |
| Cloud-4G          | eth0      | TO-HUB            | 10.40.0.1/30    |
| Cloud-4G          | eth1      | TO-RABAT          | 10.40.1.1/30    |
| Cloud-4G          | eth2      | TO-AGADIR         | 10.40.2.1/30    |
| VyOS-Rabat        | eth0      | TO-CLOUD-FIBRE    | 10.100.1.2/30   |
| VyOS-Rabat        | eth1      | TO-CLOUD-MPLS     | 10.200.1.2/30   |
| VyOS-Rabat        | eth2      | TO-CLOUD-LTE      | 10.40.1.2/30    |
| VyOS-Rabat        | eth3      | TO-FORTI-RABAT    | 10.20.1.1/30    |
| Forti-Spoke-Rabat | port1     | WAN-VYOS          | 10.20.1.2/30    |
| Forti-Spoke-Rabat | port2     | LAN               | 192.168.1.1/24  |
| VyOS-Agadir       | eth0      | TO-CLOUD-FIBRE    | 10.100.2.2/30   |
| VyOS-Agadir       | eth1      | TO-CLOUD-MPLS     | 10.200.2.2/30   |
| VyOS-Agadir       | eth2      | TO-CLOUD-LTE      | 10.40.2.2/30    |
| VyOS-Agadir       | eth3      | TO-FORTI-AGADIR   | 10.20.2.1/30    |
| Forti-Spoke-Agadir| port1     | WAN-VYOS          | 10.20.2.2/30    |
| Forti-Spoke-Agadir| port2     | LAN               | 192.168.2.1/24  |
| FortiManager      | port1     | MGMT              | 192.168.100.10/24|
| FortiAnalyzer     | port1     | MGMT              | 192.168.100.20/24|

## IPsec VTI Tunnel Addresses

| Tunnel      | Transport | VTI Hub Side | VTI Spoke Side | Description          |
|-------------|-----------|-------------|----------------|----------------------|
| Hub-Rabat-1 | Fibre     | 10.254.1.1/30 | 10.254.1.2/30 | Primary — weight 300 |
| Hub-Rabat-2 | MPLS      | 10.254.2.1/30 | 10.254.2.2/30 | Secondary — weight 200|
| Hub-Rabat-3 | LTE       | 10.254.3.1/30 | 10.254.3.2/30 | Tertiary — weight 100|
| Hub-Agadir-1| Fibre     | 10.254.4.1/30 | 10.254.4.2/30 | Primary — weight 300 |
| Hub-Agadir-2| MPLS      | 10.254.5.1/30 | 10.254.5.2/30 | Secondary — weight 200|
| Hub-Agadir-3| LTE       | 10.254.6.1/30 | 10.254.6.2/30 | Tertiary — weight 100|

## LAN Subnets

| Site        | Subnet           | Gateway         |
|-------------|-----------------|-----------------|
| HUB (Casa)  | 192.168.100.0/24 | 192.168.100.1  |
| Rabat       | 192.168.1.0/24   | 192.168.1.1    |
| Agadir      | 192.168.2.0/24   | 192.168.2.1    |

## BGP AS Numbers

| Device      | AS Number |
|-------------|-----------|
| VyOS-Hub    | 65000     |
| VyOS-Rabat  | 65101     |
| VyOS-Agadir | 65102     |

## Link Quality Simulation (tc/netem)

| ISP Router  | Latency      | Jitter | Loss | Priority |
|-------------|-------------|--------|------|----------|
| Cloud-Fibre | 5 ms ± 1 ms  | 1 ms   | 0.1% | 1 (Primary)   |
| Cloud-MPLS  | 15 ms ± 3 ms | 3 ms   | 0.5% | 2 (Secondary) |
| Cloud-4G    | 50 ms ± 20 ms| 20 ms  | 2.0% | 3 (Tertiary)  |
