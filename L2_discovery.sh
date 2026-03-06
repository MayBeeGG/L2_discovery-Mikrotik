#!/bin/bash

echo "--- MikroTik WinBox 4 L2-Discovery Fix ---"

# 1. Verfügbare Interfaces auflisten (außer Loopback)
echo "[*] Verfügbare Netzwerk-Interfaces:"
INTERFACES=($(ip -o link show | awk -F': ' '{print $2}' | grep -v 'lo'))

if [ ${#INTERFACES[@]} -eq 0 ]; then
    echo "[!] Keine Interfaces gefunden!"
    exit 1
fi

# Auswahl-Menü für den User
for i in "${!INTERFACES[@]}"; do
    echo "  $((i+1))) ${INTERFACES[$i]}"
done

read -p "Wähle ein Interface (1-${#INTERFACES[@]}): " CHOICE

# Validierung der Eingabe
if [[ ! $CHOICE =~ ^[0-9]+$ ]] || [ $CHOICE -lt 1 ] || [ $CHOICE -gt ${#INTERFACES[@]} ]; then
    echo "[!] Ungültige Auswahl."
    exit 1
fi

SELECTED_INTERFACE=${INTERFACES[$((CHOICE-1))]}
echo "[*] Gewähltes Interface: $SELECTED_INTERFACE"

# 2. Firewall (UFW) Ports öffnen
if command -v ufw > /dev/null; then
    echo "[*] Überprüfe UDP-Ports in der Firewall..."
    sudo ufw allow 5678/udp comment 'MikroTik MNDP'
    sudo ufw allow 20561/udp comment 'MikroTik MAC-Winbox'
    sudo ufw reload
else
    echo "[!] UFW nicht gefunden. Bitte Firewall manuell prüfen (Ports 5678 & 20561 UDP)."
fi

# 3. Interface forcieren (Promiscuous Mode)
echo "[*] Aktiviere Promiscuous Mode auf $SELECTED_INTERFACE..."
sudo ip link set "$SELECTED_INTERFACE" promisc on

echo "---------------------------------------------------------"
echo "[+] Erledigt! Starte jetzt WinBox 4."
echo "[i] Falls die Liste leer bleibt: WinBox 4 benötigt unter Linux"
echo "    manchmal trotzdem eine (beliebige) IP auf dem Interface."
echo "---------------------------------------------------------"
