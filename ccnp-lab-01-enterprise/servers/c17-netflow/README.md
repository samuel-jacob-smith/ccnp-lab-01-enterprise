# C17 – NetFlow collector (Ubuntu)

C17 listens for NetFlow v5 on UDP 2055 from R11 (`ip flow-export destination 192.168.7.177 2055`).

## 1. Network configuration

`99-netflow.yaml` (copy of `/etc/netplan/99-netflow.yaml` on C17). Replace this example with the real file from the node before publishing:

```yaml
network:
  version: 2
  ethernets:
    ens2:
      dhcp4: false
      addresses:
        - 192.168.7.177/26
        - "2001:db8:acad:17::17/64"
      routes:
        - to: default
          via: 192.168.7.129
        - to: "::/0"
          via: "2001:db8:acad:17::7"
```

## 2. Collector

1. Copy the [python-netflow](https://github.com/bitkeks/python-netflow-v9-softflowd) package onto C17 (the lab node has no internet access; see the report's NetFlow section for the method used).
2. Start the collector: `python3 -m netflow.collector -p 2055 -D`
3. Generate a flow (for example, ping R3 from R12) and watch C17 log a v5 ExportPacket from 10.0.0.11.
