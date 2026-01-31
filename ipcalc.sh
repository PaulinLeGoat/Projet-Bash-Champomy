#!/bin/bash -u
# Auteurs : Paulin Kuhn, Maxime Dorel
# Projet : Champomy.sh - DACS 2025-2026

# VARIABLES (COULEURS) 
# source pour couleur: http://www.linuxfocus.org/Francais/May2004/article335.shtml
# Codes ANSI (Rouge 31, Vert 32, Gras 1, Reset 0)
C_ROUGE='\033[1;31m'
C_VERT='\033[1;32m'
C_RESET='\033[0m'

# --- GESTION OPTION -C ---
# On vérifie s'il y a au moins un argument
if [ $# -gt 0 ]; then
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
    # Affiche $1 en rouge et reset
    echo -e "${C_ROUGE}${1}${C_RESET}"
}

function vert() {
    # Affiche $1 en vert et reset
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
# Contrainte : UTILISER UNIQUEMENT DES BUILTINS BASH ((...)), [[...]], ${...}

function sansZerosNonSignificatifs() {
    # TODO: Nettoyer l'entrée (ex: "010" -> "10")
    :
}

function decimalVersBinaire() {
    # TODO: Convertir un entier décimal en 32 bits binaire
    :
}

function IPv4VersDecimal() {
    # TODO: Convertir une IP X.X.X.X en un entier décimal
    :
}

function decimalVersIPv4() {
    # TODO: Convertir un entier décimal en format X.X.X.X
    :
}

function extraireTailleMasqueReseau() {
    # TODO: Isoler la partie après le '/' (CIDR)
    :
}

function prefixeVersMasque() {
    # TODO: Convertir un CIDR (ex: 24) en masque décimal
    :
}

function IPv4Valide() {
    # TODO: Valider le format global. Retourner 0 si OK, 1 si Erreur.
    :
}

# --- FONCTION PRINCIPALE (COORDONATEUR) ---

function afficherInformationsIPv4() {
    local entree="$1"

    # --- ETAPE 1 : VALIDATION (Appel de la fonction de Maxime) ---
    # On utilise la fonction backend. Si elle renvoie 1 (erreur), on affiche rouge.
    if ! IPv4Valide "$entree"; then
        echo -n "=> Adresse IPv4 invalide: "
        rouge "=> Adresse IPv4 invalide: $entree"
        return
    fi

    # --- ETAPE 2 : VALEURS TEMPORAIRES (MOCK) ---
    # TODO: A supprimer une fois que Maxime a fini les fonctions de conversion.
    # Je laisse ça pour que tu puisses tester ton alignement visuel tout de suite.
    
    local ip_fournie="0.0.0.0" cidr="0" dec_ip="0" hex_ip="0" bin_ip="0"
    local net_ip="0.0.0.0" mask_ip="0.0.0.0" mask_dec="0" mask_hex="0" mask_bin="0"
    local bcast_ip="0.0.0.0" nb_hotes="0" puissance="0" wildcard="0.0.0.0"
    local range_start="" range_end="" utile_start="" utile_end=""

    # Simulation des données du PDF pour l'affichage
    if [ "$entree" = "168.228.158.251/22" ]; then
        ip_fournie="168.228.158.251"
        cidr="22"
        dec_ip="2833555195"; hex_ip="0xa8e49efb"
        bin_ip="10101000111001001001111011111011"
        net_ip="168.228.156.0"
        mask_ip="255.255.252.0"; mask_dec="4294966272"; mask_hex="0xfffffc00"
        mask_bin="11111111111111111111110000000000"
        bcast_ip="168.228.159.255"
        nb_hotes="1024"; puissance="10"
        wildcard="0.0.3.255"
        range_start="168.228.156.0"; range_end="168.228.159.255"
        utile_start="168.228.156.1"; utile_end="168.228.159.254"
    fi

    # --- ETAPE 3 : AFFICHAGE (FRONTEND) ---
    # Utilisation de printf pour l'alignement strict (comme des tabulations fixes)
    # %-32s veut dire : "Ecrit le texte et complète avec des espaces jusqu'à 32 chars"
    
    vert "=> IPv4: $entree"
    
    # Bloc 1 : IP fournie
    # Note: La 2eme ligne n'a rien à gauche (""), c'est pour aligner sous la valeur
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
    # On gère l'affichage selon le masque (pas d'intervalle utile pour /31 et /32)
    if [ "$cidr" -lt 31 ]; then
        printf "%-32s %s - %s\n" "Intervalle complet:" "$range_start" "$range_end"
        printf "%-32s %s - %s\n" "Intervalle utile:" "$utile_start" "$utile_end"
    elif [ "$cidr" -eq 31 ]; then
        printf "%-32s %s - %s\n" "Intervalle complet:" "$range_start" "$range_end"
    fi
}

# --- TRAITEMENT DES ARGUMENTS (MAIN LOOP) ---

# Si aucun argument (ou s'il n'y avait que -c et rien derrière), on affiche usage
if [ $# -eq 0 ]; then
    usage
fi

# Boucle sur tous les arguments restants (les IPs)
for ip in "$@"; do
    afficherInformationsIPv4 "$ip"
done