#!/bin/bash

# ==============================
# Colores
# ==============================
RED="\e[31m"
GREEN="\e[32m"
YELLOW="\e[33m"
BLUE="\e[34m"
CYAN="\e[36m"
WHITE="\e[97m"
RESET="\e[0m"
BOLD="\e[1m"

# ==============================
# Comprobaciones
# ==============================
if ! command -v jq >/dev/null 2>&1; then
  echo -e "${RED}[!] ERROR:${RESET} jq no está instalado"
  echo -e "${YELLOW}    sudo apt update && sudo apt install -y jq${RESET}"
  exit 1
fi

# ==============================
# Entrada
# ==============================
if [ -z "$1" ]; then
  read -p "Introduce el nombre de la herramienta a buscar en GitHub: " TOOL
else
  TOOL="$1"
fi

if [ -z "$TOOL" ]; then
  echo -e "${RED}[!] No se proporcionó ninguna herramienta${RESET}"
  exit 1
fi

RESULTS=10
QUERY=$(echo "$TOOL" | sed 's/ /+/g')

# ==============================
# Banner
# ==============================
echo
echo -e "${CYAN}${BOLD}========[ ZeroDay GitHub Recon ]========${RESET}"
echo -e "${GREEN}[+] Buscando repositorios:${RESET} ${WHITE}${TOOL}${RESET}"
echo

# ==============================
# Encabezado tabla estilo MySQL
# ==============================
echo -e "${BLUE}+-----------------------------------+--------+--------------+-------------+---------------------------------------------+${RESET}"
echo -e "${BLUE}|${RESET} ${BOLD}REPOSITORIO${RESET}                       ${BLUE}|${RESET} ${BOLD}STARS${RESET}  ${BLUE}|${RESET} ${BOLD}ACTUALIZADO${RESET}   ${BLUE}|${RESET} ${BOLD}DISPONIBLE${RESET}  ${BLUE}|${RESET} ${BOLD}URL${RESET}                                      ${BLUE}|${RESET}"
echo -e "${BLUE}+-----------------------------------+--------+--------------+-------------+---------------------------------------------+${RESET}"

# ==============================
# Request GitHub
# ==============================
RESPONSE=$(curl -s   -H "User-Agent: ZeroDay-GitHub-Search"   "https://api.github.com/search/repositories?q=${QUERY}&sort=stars&order=desc&per_page=${RESULTS}")

TOTAL=$(echo "$RESPONSE" | jq '.total_count')

if [ "$TOTAL" -eq 0 ]; then
  echo -e "${YELLOW}[!] No se encontraron repositorios para '${TOOL}'${RESET}"
  exit 0
fi

# ==============================
# Procesar resultados
# ==============================
echo "$RESPONSE" | jq -r '.items[] |
[
  .full_name,
  (.stargazers_count | tostring),
  (.updated_at | split("T")[0]),
  (if .archived == true then "NO" else "YES" end),
  .html_url
] | @tsv' |
while IFS=$'\t' read -r repo stars updated available url; do

  repo_disp="${repo:0:33}"
  url_disp="${url:0:43}"

  if [ "$available" = "YES" ]; then
    AVAIL_COLOR="${GREEN}"
  else
    AVAIL_COLOR="${RED}"
  fi

  printf "${BLUE}|${RESET} ${WHITE}%-33s${RESET} ${BLUE}|${RESET} ${YELLOW}%6s${RESET} ${BLUE}|${RESET} ${CYAN}%-12s${RESET} ${BLUE}|${RESET} ${AVAIL_COLOR}%-11s${RESET} ${BLUE}|${RESET} ${GREEN}%-43s${RESET}\n"     "$repo_disp" "$stars" "$updated" "$available" "$url_disp"

done

echo -e "${BLUE}+-----------------------------------+--------+--------------+-------------+---------------------------------------------+${RESET}"
echo
echo -e "${CYAN}${BOLD}========[ ZeroDay • Recon Finished ]========${RESET}"
