#!/bin/bash
# Installation des dépendances de blea dans un environnement virtuel Python (venv).
# Rien n'est installé avec "pip3" au niveau système (compatible Debian 12+ / PEP 668).
# Le venv est hors du dossier resources/ : celui-ci est archivé et envoyé aux démons distants.
PROGRESS_FILE=/tmp/dependancy_blea_in_progress
if [ ! -z $1 ]; then
	PROGRESS_FILE=$1
fi
VENV=${BLEA_VENV:-/opt/blea-venv}
touch ${PROGRESS_FILE}
echo 0 >${PROGRESS_FILE}
echo "********************************************************"
echo "*			 Installation des dépendances			 *"
echo "********************************************************"
echo "Environnement virtuel : ${VENV}"
sudo apt-get update
echo 20 >${PROGRESS_FILE}
# Paquets système : outils de compilation (bluepy-helper), python3 + venv, bluez, rfkill
sudo apt-get install -y python3 python3-dev python3-venv python3-pip build-essential bluetooth bluez libffi-dev libssl-dev libbluetooth-dev libglib2.0-dev git rfkill
echo 40 >${PROGRESS_FILE}
# (Re)création propre du venv : une ancienne version cassée ne doit pas rester
sudo rm -rf ${VENV}
sudo python3 -m venv ${VENV}
if [ ! -x ${VENV}/bin/python3 ]; then
	echo "ERREUR : impossible de créer le venv ${VENV}"
	rm ${PROGRESS_FILE}
	exit 1
fi
sudo ${VENV}/bin/python3 -m pip install --upgrade pip wheel setuptools
echo 50 >${PROGRESS_FILE}
# Dépendances indispensables au démon (blead.py)
sudo ${VENV}/bin/python3 -m pip install pyudev pyserial requests numpy pillow pycryptodome
if [ $? -ne 0 ]; then
	echo "ERREUR : installation des dépendances Python en échec"
	rm ${PROGRESS_FILE}
	exit 1
fi
echo 70 >${PROGRESS_FILE}
# bluepy compile bluepy-helper (nécessite libglib2.0-dev)
sudo ${VENV}/bin/python3 -m pip install bluepy
if [ $? -ne 0 ]; then
	echo "ERREUR : installation de bluepy en échec"
	rm ${PROGRESS_FILE}
	exit 1
fi
echo 85 >${PROGRESS_FILE}
# pybluez : optionnel, utilisé seulement par les appareils timebox / pixoo.
# Il ne se compile plus avec les setuptools récents : un échec n'est pas bloquant.
sudo ${VENV}/bin/python3 -m pip install pybluez || echo "AVERTISSEMENT : pybluez non installé (appareils timebox/pixoo indisponibles)"
echo 90 >${PROGRESS_FILE}
sudo rfkill unblock all >/dev/null 2>&1
sudo hciconfig hci0 up >/dev/null 2>&1
sudo hciconfig hci1 up >/dev/null 2>&1
sudo hciconfig hci2 up >/dev/null 2>&1
echo 95 >${PROGRESS_FILE}
echo "Vérification des modules Python du venv :"
sudo ${VENV}/bin/python3 -c "import bluepy.btle, serial, pyudev, requests, numpy, PIL; from Crypto.Cipher import AES; print('OK')"
echo 100 >${PROGRESS_FILE}
echo "********************************************************"
echo "*			 Installation terminée					*"
echo "********************************************************"
rm ${PROGRESS_FILE}
