##setup git

git config --global user.name "sudo-snuggle" && \
git config --global user.email "yz.yasiru@gmail.com" && \
nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#gh -c gh auth login && \
git clone https://github.com/sudo-snuggle/ilium.git ~/ilium


##setup waydroid 
1. copy sytem.zip and  vendor.zip to downloads folder 
2. run this 

sudo mkdir -p /etc/waydroid-extra/images && \
nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#unzip -c sh -c '
  sudo unzip -o ~/Downloads/*system.zip -d /etc/waydroid-extra/images && \
  sudo unzip -o ~/Downloads/*vendor.zip -d /etc/waydroid-extra/images
' && \
rm -f ~/Downloads/*system.zip ~/Downloads/*vendor.zip && \
sudo waydroid init -f && \
sudo systemctl start waydroid-container


##reset waydroid 

sudo systemctl stop waydroid-container && \
sudo rm -rf /etc/waydroid-extra/images /var/lib/waydroid/data ~/.local/share/waydroid /var/lib/waydroid/waydroid.cfg && \
sudo mkdir -p /etc/waydroid-extra/images && \
nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#unzip -c sh -c '
  sudo unzip -o ~/Downloads/*system.zip -d /etc/waydroid-extra/images && \
  sudo unzip -o ~/Downloads/*vendor.zip -d /etc/waydroid-extra/images
' && \
rm -f ~/Downloads/*system.zip ~/Downloads/*vendor.zip && \
sudo waydroid init -f && \
sudo systemctl start waydroid-container


## setup teleram downloader pw
read -rsp "New password: " P; echo
printf '%s\n' "$P" | sudo docker exec -i telegram-downloader tgdl-server setup --password-stdin
unset P