# xenixia installer which wipes the host's disks, then installs that host
# usage: install <host>

host="${1:-}"
repo="https://github.com/dlukacik/xenixia"
work="/tmp/xenixia"

if [[ -z "$host" ]]; then
  echo "usage: install <host>   e.g. install nixVM"
  exit 1
fi

if [[ $EUID -ne 0 ]]; then
  echo "run me as root: type 'sudo -i' first"
  exit 1
fi

# get a fresh copy of the config
rm -rf "$work"
git clone --depth 1 "$repo" "$work"
cd "$work"

# show which disks this host's disko layout will erase
disks=$(nix eval --json ".#nixosConfigurations.$host.config.disko.devices.disk" \
  --apply 'd: map (x: x.device) (builtins.attrValues d)' | jq -r '.[]')

echo
echo "installing $host - this will ERASE everything on:"
for d in $disks; do
  lsblk -no PATH,SIZE,MODEL "$d" | head -1
done
echo
read -rp "type the host name to continue: " answer
if [[ "$answer" != "$host" ]]; then
  echo "names don't match, so nothing happened"
  exit 1
fi

# partition, format and mount at /mnt
disko --mode destroy,format,mount --yes-wipe-all-disks --flake ".#$host"

echo "disks are ready and mounted at /mnt"

