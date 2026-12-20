##setup git

git config --global user.name "sudo-snuggle" && \
git config --global user.email "yz.yasiru@gmail.com" && \
nix --extra-experimental-features 'nix-command flakes' shell nixpkgs#gh -c gh auth login && \
git clone https://github.com/sudo-snuggle/ilium.git ~/ilium