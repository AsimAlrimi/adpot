import json
import os

class ConfigLoader:
    def __init__(self):
        self.attacks_config = None
        self.decoys_config = None
        self.cves_config = None
        self.enums_config = None
        self.old_protocols_config = None
        self.honeytokens_config = None
        self.load_configs()

    def load_configs(self):
        """Load all configuration files"""
        self.load_attacks_config()
        self.load_decoys_config()
        self.load_cves_config()
        self.load_enums_config()
        self.load_old_protocols_config()
        self.load_honeytokens_config()


    def load_attacks_config(self):
        """Load attacks configuration from JSON file"""
        config_path = os.path.join(os.path.dirname(__file__), 'attacks.json')
        try:
            with open(config_path, 'r') as f:
                self.attacks_config = json.load(f)
        except Exception as e:
            print(f"Error loading attacks config: {str(e)}")
            self.attacks_config = {"attacks": {}}

    def load_decoys_config(self):
        """Load decoys configuration from JSON file"""
        config_path = os.path.join(os.path.dirname(__file__), 'decoys.json')
        try:
            with open(config_path, 'r') as f:
                self.decoys_config = json.load(f)
        except Exception as e:
            print(f"Error loading decoys config: {str(e)}")
            self.decoys_config = {"decoys": {}}

    def load_cves_config(self):
        """Load CVEs configuration from JSON file"""
        config_path = os.path.join(os.path.dirname(__file__), 'cves.json')
        try:
            with open(config_path, 'r') as f:
                self.cves_config = json.load(f)
        except Exception as e:
            print(f"Error loading CVEs config: {str(e)}")
            self.cves_config = {"cves": {}}

    def load_enums_config(self):
        """Load enums configuration from JSON file"""
        config_path = os.path.join(os.path.dirname(__file__), 'enums.json')
        try:
            with open(config_path, 'r') as f:
                self.enums_config = json.load(f)
        except Exception as e:
            print(f"Error loading enums config: {str(e)}")
            self.enums_config = {"enums": {}}

    def load_old_protocols_config(self):
        """Load old protocols configuration from JSON file"""
        config_path = os.path.join(os.path.dirname(__file__), 'oldprotocols.json')
        try:
            with open(config_path, 'r') as f:
                self.old_protocols_config = json.load(f)
        except Exception as e:
            print(f"Error loading old protocols config: {str(e)}")
            self.old_protocols_config = {"old_protocols": {}}

    def load_honeytokens_config(self):
        """Load honeytokens configuration from JSON file"""
        config_path = os.path.join(os.path.dirname(__file__), 'honeytokens.json')
        try:
            with open(config_path, 'r') as f:
                self.honeytokens_config = json.load(f)
        except Exception as e:
            print(f"Error loading honeytokens config: {str(e)}")
            self.honeytokens_config = {"honeytokens": {}}
    
    def get_attack_command(self, attack_name):
        """Get the command for a specific attack"""
        return self.attacks_config.get('attacks', {}).get(attack_name, {}).get('command', '')

    def get_attack_status_check(self, attack_name):
        """Get the status check command for a specific attack"""
        return self.attacks_config.get('attacks', {}).get(attack_name, {}).get('status_check', '')

    def get_attack_type(self, attack_name):
        """Get the type of attack (network or user)"""
        return self.attacks_config.get('attacks', {}).get(attack_name, {}).get('type', 'network')

    def get_user_based_attacks(self):
        """Get list of user-based attacks"""
        return [
            name for name, config in self.attacks_config.get('attacks', {}).items()
            if config.get('type') == 'user'
        ]

    def get_network_based_attacks(self):
        """Get list of network-based attacks"""
        return [
            name for name, config in self.attacks_config.get('attacks', {}).items()
            if config.get('type') == 'network'
        ]

    def get_all_attacks(self):
        """Get list of all attacks"""
        return list(self.attacks_config.get('attacks', {}).keys())

    # Decoy methods
    def get_decoy_command(self, decoy_name):
        """Get the command for a specific decoy"""
        return self.decoys_config.get('decoys', {}).get(decoy_name, {}).get('command', '')

    def get_decoy_status_check(self, decoy_name):
        """Get the status check command for a specific decoy"""
        return self.decoys_config.get('decoys', {}).get(decoy_name, {}).get('status_check', '')

    def get_decoy_type(self, decoy_name):
        """Get the type of decoy (decoy or user_decoy)"""
        return self.decoys_config.get('decoys', {}).get(decoy_name, {}).get('type', 'decoy')

    def get_user_based_decoys(self):
        """Get list of user-based decoys"""
        return [
            name for name, config in self.decoys_config.get('decoys', {}).items()
            if config.get('type') == 'user_decoy'
        ]

    def get_network_based_decoys(self):
        """Get list of network-based decoys"""
        return [
            name for name, config in self.decoys_config.get('decoys', {}).items()
            if config.get('type') == 'decoy'
        ]

    def get_all_decoys(self):
        """Get list of all decoys"""
        return list(self.decoys_config.get('decoys', {}).keys())

    # CVEs
    def get_cves(self):
        """Get list of all CVEs"""
        return list(self.cves_config.get('cves', {}).keys())
    
    def get_cve_command(self, cve_name):
        """Get the command for a specific CVE"""
        return self.cves_config.get('cves', {}).get(cve_name, {}).get('command', '')
    
    def get_cve_status_check(self, cve_name):
        """Get the status check command for a specific CVE"""
        return self.cves_config.get('cves', {}).get(cve_name, {}).get('status_check', '')
    
    # Enums

    def get_enums(self):
        """Get list of all enums"""
        return list(self.enums_config.get('enums', {}).keys())
    
    def get_enum_command(self, enum_name):
        """Get the command for a specific enum"""
        return self.enums_config.get('enums', {}).get(enum_name, {}).get('command', '')
    
    def get_enum_status_check(self, enum_name):
        """Get the status check command for a specific enum"""
        return self.enums_config.get('enums', {}).get(enum_name, {}).get('status_check', '')
    
    # Old Protocols

    def get_old_protocols(self):
        """Get list of all old protocols"""
        return list(self.old_protocols_config.get('old_protocols', {}).keys())
    
    def get_old_protocol_command(self, old_protocol_name):
        """Get the command for a specific old protocol"""
        return self.old_protocols_config.get('old_protocols', {}).get(old_protocol_name, {}).get('command', '')
    
    def get_old_protocol_status_check(self, old_protocol_name):
        """Get the status check command for a specific old protocol"""
        return self.old_protocols_config.get('old_protocols', {}).get(old_protocol_name, {}).get('status_check', '')

    # Honeytokens

    def get_honeytokens(self):
        """Get list of all honeytokens"""
        return list(self.honeytokens_config.get('honeytokens', {}).keys())

    def get_honeytoken_command(self, honeytoken_name):
        """Get the command for a specific honeytoken"""
        return self.honeytokens_config.get('honeytokens', {}).get(honeytoken_name, {}).get('command', '')
    
    def get_honeytoken_status_check(self, honeytoken_name):
        """Get the status check command for a specific honeytoken"""
        return self.honeytokens_config.get('honeytokens', {}).get(honeytoken_name, {}).get('status_check', '')

    def get_honeytoken_memo(self, honeytoken_name):
        """Get the memo for a specific honeytoken"""
        return self.honeytokens_config.get('honeytokens', {}).get(honeytoken_name, {}).get('memo', '')
