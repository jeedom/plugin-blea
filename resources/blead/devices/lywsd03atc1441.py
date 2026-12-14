# coding: utf-8
import logging
import globals

# Firmware alternatif des Xiaomi LYWSD03MMC : les mesures sont diffusées en advertising
# (service data UUID 0x181A), sans connexion ni bindkey.
# Format atc1441 : https://github.com/atc1441/ATC_MiThermometer#advertising-format-of-the-custom-firmware
# Format « custom » pvvx : https://github.com/pvvx/ATC_MiThermometer#custom-format-all-data-little-endian

class Lywsd03Atc1441():
	def __init__(self):
		self.name = 'lywsd03atc1441'
		self.ignoreRepeat = False

	def isvalid(self,name,manuf='',data='',mac=''):
		if name.lower() in [self.name]:
			return True
		if data.lower().startswith("1a18") and (mac.lower().startswith("a4:c1:38")):
			return True

	def parse(self,data,mac,name,manuf):
		action={}
		action['present'] = 1
		data = data.lower()
		logging.debug("Lywsd03Atc1441 PARSE data: %s for %s " % (data, len(data)) )
		if not data.startswith("1a18"):
			return action
		if len(data) == 30:
			# atc1441 (big endian) : MAC(6) temp int16 x0.1 / humidité uint8 / batterie % uint8 / batterie mV uint16 / compteur uint8
			received = bytearray.fromhex(data[4:])
			action['temperature'] = int.from_bytes(received[6:8], byteorder='big', signed=True) / 10.0
			action['moisture'] = received[8]
			action['battery'] = received[9]
		elif len(data) == 34:
			# pvvx custom (little endian) : MAC(6) temp int16 x0.01 / humidité uint16 x0.01 / batterie mV uint16 / batterie % uint8 / compteur / flags
			received = bytearray.fromhex(data[4:])
			action['temperature'] = int.from_bytes(received[6:8], byteorder='little', signed=True) / 100.0
			action['moisture'] = int.from_bytes(received[8:10], byteorder='little') / 100.0
			action['battery'] = received[12]
		else:
			logging.debug('Lywsd03Atc1441------ Unknown advertising format (length %s)' % len(data))
			return action
		logging.debug('Lywsd03Atc1441------ Advertising Data=> ' + str(action))
		return action

	def read(self,mac):
		# Toutes les mesures arrivent par advertising : rien à lire en connexion
		return {}

globals.COMPATIBILITY.append(Lywsd03Atc1441)
