#!/bin/bash -u
# Auteurs : Paulin Kuhn, Maxime Dorel
# Projet : Champomy.sh - DACS 2025-2026

# --- VARIABLES (COULEURS) ---
# source: http://www.linuxfocus.org/Francais/May2004/article335.shtml
C_ROUGE='\033[1;31m'
C_VERT='\033[1;32m'
C_RESET='\033[0m'

# --- GESTION OPTION -C ---
if [ $# -gt 0 ]; then
    # Utilisation de -o pour le OU logique (cf cours)
    if [ "$1" = "-c" -o "$1" = "-C" ]; then
        C_ROUGE=""
        C_VERT=""
        C_RESET=""
        shift 
    fi
fi

# --- FONCTIONS D'AFFICHAGE (FRONTEND) ---
# Responsable : Paulin

function rouge() {
    echo -e "${C_ROUGE}${1}${C_RESET}"
}

function vert() {
    echo -e "${C_VERT}${1}${C_RESET}"
}

function usage() {
    echo "Usage:"
    echo " ipcalc.sh [-C] ADRESSEIPv4 [ADRESSEIPv4]+"
    echo ""
    echo "Avec ADRESSEIPv4 du type:"
    echo " 1.2.3.4"
    echo " 1.2.3.0/24"
    echo " 1.2.3.4/32"
    echo " 1.2.3.4/13"
    echo " -C pour ne pas avoir de couleurs"
}

# --- FONCTIONS LOGIQUES & CALCULS (BACKEND) ---
# Responsable : Maxime
# TODO: Maxime remplacera ces echos par la vraie logique mathématique.
# Pour l'instant, on renvoie les valeurs de l'exemple 168.228.158.251/22

function sansZerosNonSignificatifs() {
    # Mock: renvoie juste l'argument
    echo "$1"
}

function decimalVersBinaire() {
    # Mock: renvoie le binaire de l'exemple
    echo "10101000111001001001111011111011"
}

function IPv4VersDecimal() {
    # Mock: renvoie le décimal de l'exemple
    echo "2833555195"
}

function decimalVersIPv4() {
    # Mock: renvoie une IP fictive (Network ou Broadcast)
    # On renvoie l'adresse réseau de l'exemple
    echo "168.228.156.0"
}

function extraireTailleMasqueReseau() {
    local entree="$1"
    # Petite logique pour simuler le comportement réel
    # Si y'a un slash, on renvoie ce qu'il y a après, sinon 32
    if [[ "$entree" == *"/"* ]]; then
        echo "${entree##*/}"
    else
        echo "32"
    fi
}

function prefixeVersMasque() {
    # Mock: Renvoie le masque décimal de l'exemple (/22)
    echo "4294966272"
}

function IPv4Valide() {
    local ip="$1"
    # Mock: On dit que tout est valide sauf "pouet" pour tester l'erreur
    if [ "$ip" = "pouet" ]; then
        return 1
    fi
    return 0
}

# --- FONCTION PRINCIPALE (COORDONATEUR) ---

function afficherInformationsIPv4() {
    local entree="$1"

    # --- ETAPE 1 : VALIDATION ---
    if ! IPv4Valide "$entree"; then
        rouge "=> Adresse IPv4 invalide: $entree"
        return
    fi

    # --- ETAPE 2 : RECUPERATION DES DONNEES (INTEGRATION) ---
    # C'est ici que ton code appelle les fonctions de Maxime.
    # Comme ce sont des mocks, les valeurs seront fixes, mais la logique tourne.

    # 1. Séparation IP / CIDR (Bash string manipulation)
    local ip_fournie="${entree%%/*}"
    local cidr=$(extraireTailleMasqueReseau "$entree")

    # 2. Appels aux fonctions de conversion (Simulation)
    local dec_ip=$(IPv4VersDecimal "$ip_fournie")
    local bin_ip=$(decimalVersBinaire "$dec_ip")
    # Conversion Hexa via printf (c'est standard bash)
    local hex_ip=$(printf "0x%x" "$dec_ip")

    # 3. Récupération des infos Masque/Réseau (Valeurs du Mock)
    # Normalement on calcule tout ça, ici on prend les valeurs fixes du mock
    local mask_dec=$(prefixeVersMasque "$cidr")
    local mask_ip="255.255.252.0" # Mocké car difficile à calculer sans logique
    local mask_hex=$(printf "0x%x" "$mask_dec")
    local mask_bin="11111111111111111111110000000000" # Mocké

    # 4. Infos Réseau / Broadcast (Valeurs du Mock pour l'exemple)
    local net_ip=$(decimalVersIPv4 "fake_param") # Renverra 168.228.156.0
    local bcast_ip="168.228.159.255" # Valeur dure pour l'exemple
    local nb_hotes="1024"
    local puissance="10"
    local wildcard="0.0.3.255"
    
    # 5. Intervalles (Valeurs du Mock)
    local range_start="168.228.156.0"
    local range_end="168.228.159.255"
    local utile_start="168.228.156.1"
    local utile_end="168.228.159.254"

    # --- ETAPE 3 : AFFICHAGE (FRONTEND) ---
    
    vert "=> IPv4: $entree"
    
    # Bloc 1 : IP fournie
    printf "%-32s decimal: %s, hexadecimal: %s\n" "Adresse fournie: $ip_fournie" "$dec_ip" "$hex_ip"
    printf "%-32s binaire: %sb\n" "" "$bin_ip"
    echo "" 

    # Bloc 2 : Réseau et Masque
    printf "%-32s %s\n" "Adresse du reseau:" "$net_ip"
    printf "%-32s %s (bits: %s)\n" "Masque du reseau:" "$mask_ip" "$cidr"
    printf "%-32s decimal: %s, hexadecimal: %s\n" "" "$mask_dec" "$mask_hex"
    printf "%-32s binaire: %sb\n" "" "$mask_bin"
    
    # Bloc 3 : Broadcast et Wildcard
    printf "%-32s %s\n" "Adresse de broadcast:" "$bcast_ip"
    printf "%-32s %s (2^%s)\n" "Adresses dans le reseau:" "$nb_hotes" "$puissance"
    printf "%-32s %s\n" "Masque wildcard Cisco:" "$wildcard"
    echo ""

    # Bloc 4 : Intervalles
    if [ "$cidr" -lt 31 ]; then
        printf "%-32s %s - %s\n" "Intervalle complet:" "$range_start" "$range_end"
        printf "%-32s %s - %s\n" "Intervalle utile:" "$utile_start" "$utile_end"
    elif [ "$cidr" -eq 31 ]; then
        printf "%-32s %s - %s\n" "Intervalle complet:" "$range_start" "$range_end"
    fi
}

# --- TRAITEMENT DES ARGUMENTS (MAIN LOOP) ---

if [ $# -eq 0 ]; then
    usage
fi

for ip in "$@"; do
    afficherInformationsIPv4 "$ip"
done