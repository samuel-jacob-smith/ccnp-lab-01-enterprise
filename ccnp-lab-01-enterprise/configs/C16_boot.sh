# insert more commands here
# ip address add dev eth1 10.0.0.1/24
# ip link set dev eth1 up
#
# keep the next line to indicate that the machine is ready

ip address add 192.168.7.66/26 dev eth0
ip -6 addr add 2001:db8:acad:16::16/64 dev eth0
ip link set dev eth0 up
ip route add default via 192.168.7.65
ip -6 route add default via 2001:db8:acad:16::7 dev eth0
ip -4 addr show dev eth0 >/dev/console 2>&1
ip -6 addr show dev eth0 >/dev/console 2>&1
ip route show >/dev/console 2>&1
ping -c 3 192.168.7.65 >/dev/console 2>&1
echo "READY" >/dev/console
exit 0

