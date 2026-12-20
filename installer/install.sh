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

# temporary swap while installing
if [[ "$(findmnt -no FSTYPE /mnt)" == "zfs" ]]; then
  # swap files don't work on ZFS so use compressed RAM instead
  modprobe zram
  swapdev=$(zramctl --find --size 4G)
  mkswap "$swapdev" > /dev/null
else
  swapdev=/mnt/swapfile
  fallocate -l 8G "$swapdev"
  chmod 600 "$swapdev"
  mkswap "$swapdev" > /dev/null
fi
swapon "$swapdev"
echo "temporary swap is on ($swapdev)"

# hardware file, only for hosts that have one in hosts/hardware/
hw="hosts/hardware/$host.nix"
if [[ -f "$hw" ]]; then
  nixos-generate-config --root /mnt --no-filesystems --show-hardware-config > "$hw"
  echo "wrote $hw"
fi

# age key, so secrets and the login password work on first boot
case "$host" in
  incusSager | nixVault) note="Xenixia Age Key: $host" ;;
  *) note="Xenixia SOPS Age Key" ;;
esac

key=""
echo
echo "fetching \"$note\" from Bitwarden"
read -rp "get it from Bitwarden? [Y/n] " use_bw
if [[ "$use_bw" != "n" ]] && session=$(bw login --raw); then
  key=$(bw list items --search "$note" --session "$session" \
    | jq -r --arg n "$note" '.[] | select(.name == $n) | .notes' \
    | grep -m1 '^AGE-SECRET-KEY-' || true)
  bw logout > /dev/null || true
fi

if [[ -z "$key" ]]; then
  echo "couldn't get the key from Bitwarden"
  read -rsp "paste the AGE-SECRET-KEY-... line (hidden): " key
  echo
fi

# make sure it's the right key... its public key has to be in .sops.yaml
if ! public=$(age-keygen -y <<< "$key" 2> /dev/null) || ! grep -qF "$public" .sops.yaml; then
  echo "that key doesn't match any key in .sops.yaml, stopping before install"
  echo "the disks are formatted but nothing is installed, just run the installer again :)"
  exit 1
fi

install -d -m 700 /mnt/var/lib/sops-nix
(umask 077 && printf '%s\n' "$key" > /mnt/var/lib/sops-nix/key.txt)
unset key
echo "age key is in place"

# install
nixos-install --flake ".#$host" --no-root-passwd

swapoff "$swapdev"
if [[ "$swapdev" == /mnt/swapfile ]]; then
  rm "$swapdev"
else
  zramctl --reset "$swapdev"
fi

# keep this copy of the repo because it has the new hardware file in it
cp -a "$work" /mnt/etc/xenixia

echo
echo "$host is installed. your config is in /etc/xenixia on the new system."
read -rp "reboot now? [y/N] " again
if [[ "$again" == "y" ]]; then
  reboot
fi
