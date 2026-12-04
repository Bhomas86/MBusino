#!/usr/bin/env bash
# Read-only MQTT benchmark. Requires Bash, mosquitto_sub, timeout and awk.
# No payload values or credentials are written to the output.
set -eu
export LC_ALL=C
umask 077
host="${MQTT_HOST:-core-mosquitto}"
port="${MQTT_PORT:-1883}"
device="${MBUSINO_NAME:-MBusino}"
duration="${1:-300}"
[[ "$duration" =~ ^[0-9]+$ && "$duration" -gt 0 ]] || { echo "Invalid duration" >&2; exit 2; }
[[ "$device" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "Invalid device name" >&2; exit 2; }
read -r -p "MQTT username: " username
read -r -s -p "MQTT password: " password
echo
output="$(mktemp /tmp/mbusino-benchmark.XXXXXX)"
start="$(date +%s)"
rc=0
timeout "$duration" mosquitto_sub -h "$host" -p "$port" -u "$username" -P "$password" -V mqttv311 -R -t "$device/#" -t "homeassistant/+/$device/#" -F "%I %l %t" > "$output" || rc=$?
unset password
elapsed=$(( $(date +%s) - start ))
if (( elapsed < duration - 2 )) || [[ "$rc" != 0 && "$rc" != 124 && "$rc" != 143 ]]; then
  echo "Incomplete capture: elapsed=${elapsed}s, exit=$rc, local file=$output" >&2
  exit 1
fi
echo "=== MQTT benchmark: ${elapsed}s ==="
awk -v d="$device" -v sec="$elapsed" '
function add(k) { count[k]++; bytes[k]+=$2; topics[k]+=length($3) }
NF==3 && $2 ~ /^[0-9]+$/ {
  split($3,a,"/")
  if(a[1]=="homeassistant" && a[3]==d) k="discovery"
  else if(a[1]==d && a[2]=="settings") k="settings"
  else if(a[1]==d && a[2]=="MBus" && a[3]=="debug") k="debug"
  else if(a[1]==d && a[2]=="MBus" && a[3] ~ /^SlaveAddress[0-9]+$/) k=a[3]
  else if(a[1]==d) k="other"
  else next
  add(k); add("total")
}
END {
  printf "%-22s %10s %12s %12s %12s\n","Area","Messages","Msg/min","Payload B","Topic B"
  for(k in count) if(k!="total") printf "%-22s %10d %12.2f %12d %12d\n",k,count[k],count[k]*60/sec,bytes[k],topics[k]
  printf "%-22s %10d %12.2f %12d %12d\n","total",count["total"],count["total"]*60/sec,bytes["total"],topics["total"]
  if(!count["total"]) exit 3
}' "$output"
echo "Local capture (timestamp, payload length, topic): $output"
echo "Payload/topic bytes exclude MQTT headers, TCP/IP and broker fan-out."
