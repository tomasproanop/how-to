# Completely uninstall libre office to do a clean reinstall

sudo apt purge "libreoffice*"
sudo apt autoremove
sudo apt clean
rm -rf $HOME/.config/libreoffice
