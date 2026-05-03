from flask import Flask, jsonify, request
from flask_cors import CORS
import json
import os
from config.config_loader import ConfigLoader
from config.connection_config import (
    create_winrm_session,
    get_ps_attacks_dot_source,
    load_winrm_connection,
)
from collections import defaultdict
import subprocess



app = Flask(__name__)
CORS(app)  # Enable CORS for all routes

# Initialize configuration loader
config_loader = ConfigLoader()
PS_ATTACKS_DOT_SOURCE = get_ps_attacks_dot_source()

# Attacks

def execute_attacks(attack, user=None):
    try:
        session = create_winrm_session()

        results = {}
        command = config_loader.get_attack_command(attack)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=1, users=user) if user else command.format(value=1)}
        """
        result = session.run_ps(ps_script)
        if user:
            results[attack] = {user: {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }}
        else:
            results[attack] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def disable_attacks(attack, user=None):
    try:
        session = create_winrm_session()
                
        results = {}
        command = config_loader.get_attack_command(attack)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=0, users=user) if user else command.format(value=0)}
        """
        result = session.run_ps(ps_script)
        
        if user:
            results[attack] = {user: {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }}
        else:
            results[attack] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def attack_status(attack_names):
    try:
        session = create_winrm_session()

        attacks_statuses = {}

        for attack in attack_names:
            check_command = config_loader.get_attack_status_check(attack)

            ps_script = f"""
            {PS_ATTACKS_DOT_SOURCE}
            {check_command}
            """
            result = session.run_ps(ps_script)
            
            if result.status_code == 0:
                output = result.std_out.decode('utf-8').strip()
                attacks_statuses[attack] = {
                    'enabled': output == '1',
                    'status': 'success'
                }
            else:
                attacks_statuses[attack] = {
                    'enabled': False,
                    'status': 'failed',
                    'error': result.std_err.decode('utf-8')
                }

        return attacks_statuses

    except Exception as e:
        return {"error": str(e)}

def user_status(attack_names, user_names):  
    try:
        session = create_winrm_session()

        user_statuses = {}

        for attack in attack_names:
            check_command = config_loader.get_attack_status_check(attack)

            user_statuses.update({attack: {}})

            for user in user_names:
                user_statuses[attack].update({user: {}})

                ps_script = f"""
                {PS_ATTACKS_DOT_SOURCE}
                {check_command.format(users=user)}
                """
                result = session.run_ps(ps_script)

            
                if result.status_code == 0:
                    output = result.std_out.decode('utf-8').strip()

                    user_statuses[attack][user].update({
                        'enabled': output == '1',
                        'status': 'success'
                        }
                    )
                    
                else:
                    user_statuses[attack][user].update({
                        'enabled': False,
                        'status': 'failed',
                        'error': result.std_err.decode('utf-8')
                        }
                    )

        return user_statuses

    except Exception as e:
        return {"error": str(e)}


# Decoys

def enable_decoys(decoy, user=None):
    try:
        session = create_winrm_session()

        results = {}
        command = config_loader.get_decoy_command(decoy)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=1, users=user) if user else command.format(value=1)}
        """
        result = session.run_ps(ps_script)
        if user:
            results[decoy] = {user: {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }}
        else:
            results[decoy] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def disable_decoys(decoy, user=None):
    try:
        session = create_winrm_session()
                
        results = {}
        command = config_loader.get_decoy_command(decoy)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=0, users=user) if user else command.format(value=0)}
        """
        result = session.run_ps(ps_script)

        print(result.std_out.decode('utf-8'))
        
        if user:
            results[decoy] = {user: {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }}
        else:
            results[decoy] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def decoy_status(decoy_names):
    try:
        session = create_winrm_session()

        decoys_statuses = {}

        for decoy in decoy_names:
            check_command = config_loader.get_decoy_status_check(decoy)

            ps_script = f"""
            {PS_ATTACKS_DOT_SOURCE}
            {check_command}
            """
            result = session.run_ps(ps_script)
            
            if result.status_code == 0:
                output = result.std_out.decode('utf-8').strip()
                decoys_statuses[decoy] = {
                    'enabled': output == '1',
                    'status': 'success'
                }
            else:
                decoys_statuses[decoy] = {
                    'enabled': False,
                    'status': 'failed',
                    'error': result.std_err.decode('utf-8')
                }

        return decoys_statuses

    except Exception as e:
        return {"error": str(e)}

def decoy_user_status(decoy_names, user_names):
    try:
        session = create_winrm_session()

        user_statuses = {}

        for decoy in decoy_names:
            check_command = config_loader.get_decoy_status_check(decoy)

            user_statuses.update({decoy: {}})

            for user in user_names:
                user_statuses[decoy].update({user: {}})

                ps_script = f"""
                {PS_ATTACKS_DOT_SOURCE}
                {check_command.format(users=user)}
                """
                result = session.run_ps(ps_script)

            
                if result.status_code == 0:
                    output = result.std_out.decode('utf-8').strip()

                    user_statuses[decoy][user].update({
                        'enabled': output == '1',
                        'status': 'success'
                        }
                    )
                    
                else:
                    user_statuses[decoy][user].update({
                        'enabled': False,
                        'status': 'failed',
                        'error': result.std_err.decode('utf-8')
                        }
                    )

        return user_statuses

    except Exception as e:
        return {"error": str(e)}

def get_ad_users():
    try:
        session = create_winrm_session()

        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        Get-ADUser -Filter * -Properties Name, Department, Enabled | 
        Select-Object Name, Department, Enabled |
        ConvertTo-Json
        """

        result = session.run_ps(ps_script)
        
        if result.status_code == 0:
            users = json.loads(result.std_out.decode('utf-8'))
            # ConvertTo-Json returns either a list (many users) or an object (single user).
            if isinstance(users, list):
                return users
            if isinstance(users, dict):
                return [users]
            return {"error": "Unexpected AD users output", "details": str(users)}
        else:
            return {"error": "Failed to retrieve users", "details": result.std_err.decode('utf-8')}
    
    except Exception as e:
        return {"error": str(e)}


def _extract_ad_user_names(ad_users_result):
    """
    Accepts the return value from `get_ad_users()` and returns either:
    - list[str] of user names, or
    - dict with {"error": ...}
    """
    if isinstance(ad_users_result, dict) and ad_users_result.get("error"):
        return ad_users_result

    if not isinstance(ad_users_result, list):
        return {"error": "Invalid AD users result", "details": str(ad_users_result)}

    names = []
    for u in ad_users_result:
        if isinstance(u, dict) and "Name" in u:
            names.append(u["Name"])
    return names

# CVEs

def enable_cves(cve):
    try:
        session = create_winrm_session()

        results = {}
        command = config_loader.get_cve_command(cve)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=1)}
        """
        result = session.run_ps(ps_script)

        results[cve] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def disable_cves(cve):
    try:
        session = create_winrm_session()
                
        results = {}
        command = config_loader.get_cve_command(cve)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=0)}
        """
        result = session.run_ps(ps_script)
        
        results[cve] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def cve_status(cve_names):
    try:
        session = create_winrm_session()

        cves_statuses = {}

        for cve in cve_names:
            check_command = config_loader.get_cve_status_check(cve)

            ps_script = f"""
            {PS_ATTACKS_DOT_SOURCE}
            {check_command}
            """
            result = session.run_ps(ps_script)
            
            if result.status_code == 0:
                output = result.std_out.decode('utf-8').strip()
                cves_statuses[cve] = {
                    'enabled': output == '1',
                    'status': 'success'
                }
            else:
                cves_statuses[cve] = {
                    'enabled': False,
                    'status': 'failed',
                    'error': result.std_err.decode('utf-8')
                }

        return cves_statuses

    except Exception as e:
        return {"error": str(e)}


# Enums

def enable_enums(enum):
    try:
        session = create_winrm_session()

        results = {}
        command = config_loader.get_enum_command(enum)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=1)}
        """
        result = session.run_ps(ps_script)

        results[enum] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def disable_enums(enum):
    try:
        session = create_winrm_session()
                
        results = {}
        command = config_loader.get_enum_command(enum)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=0)}
        """
        result = session.run_ps(ps_script)
        
        results[enum] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def enum_status(enum_names):
    try:
        session = create_winrm_session()

        enums_statuses = {}

        for enum in enum_names:
            check_command = config_loader.get_enum_status_check(enum)

            ps_script = f"""
            {PS_ATTACKS_DOT_SOURCE}
            {check_command}
            """
            result = session.run_ps(ps_script)
            
            if result.status_code == 0:
                output = result.std_out.decode('utf-8').strip()
                enums_statuses[enum] = {
                    'enabled': output == '1',
                    'status': 'success'
                }
            else:
                enums_statuses[enum] = {
                    'enabled': False,
                    'status': 'failed',
                    'error': result.std_err.decode('utf-8')
                }

        return enums_statuses

    except Exception as e:
        return {"error": str(e)}


# Old Protocols

def enable_old_protocols(old_protocol):
    try:
        session = create_winrm_session()

        results = {}
        command = config_loader.get_old_protocol_command(old_protocol)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=1)}
        """
        result = session.run_ps(ps_script)

        results[old_protocol] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def disable_old_protocols(old_protocol):
    try:
        session = create_winrm_session()
                
        results = {}
        command = config_loader.get_old_protocol_command(old_protocol)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=0)}
        """
        result = session.run_ps(ps_script)
        
        results[old_protocol] = {
                'status': 'success' if result.status_code == 0 else 'failed',
                'output': result.std_out.decode('utf-8'),
                'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
            }
        return results
    except Exception as e:
        return {"error": str(e)}

def old_protocol_status(old_protocol_names):
    try:
        session = create_winrm_session()

        old_protocols_statuses = {}

        for old_protocol in old_protocol_names:
            check_command = config_loader.get_old_protocol_status_check(old_protocol)

            ps_script = f"""
            {PS_ATTACKS_DOT_SOURCE}
            {check_command}
            """
            result = session.run_ps(ps_script)
            
            if result.status_code == 0:
                output = result.std_out.decode('utf-8').strip()
                old_protocols_statuses[old_protocol] = {
                    'enabled': output == '1',
                    'status': 'success'
                }
            else:
                old_protocols_statuses[old_protocol] = {
                    'enabled': False,
                    'status': 'failed',
                    'error': result.std_err.decode('utf-8')
                }
        return old_protocols_statuses

    except Exception as e:
        return {"error": str(e)}


# Honeytokens

def enable_honeytokens(honeytoken, user):
    try:
        memo = config_loader.get_honeytoken_memo(honeytoken)

        result = subprocess.run(
            ["go", "run", "canary.go", "-email", user, "-memo", memo],
            capture_output=True,
            text=True
        )

        token = result.stdout.strip()

        session = create_winrm_session()

        results = {}
        command = config_loader.get_honeytoken_command(honeytoken)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=1, user=token)}
        """
        result = session.run_ps(ps_script)

        results[honeytoken] = {
            'status': 'success' if result.status_code == 0 else 'failed',
            'output': result.std_out.decode('utf-8'),
            'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
        }
        return results
    except Exception as e:
        return {"error": str(e)}

def disable_honeytokens(honeytoken, user):
    try:
        session = create_winrm_session()
                
        results = {}
        command = config_loader.get_honeytoken_command(honeytoken)
        
        ps_script = f"""
        {PS_ATTACKS_DOT_SOURCE}
        {command.format(value=0, user=user)}
        """
        result = session.run_ps(ps_script)
        
        results[honeytoken] = {
            'status': 'success' if result.status_code == 0 else 'failed',
            'output': result.std_out.decode('utf-8'),
            'error': result.std_err.decode('utf-8') if result.status_code != 0 else None
        }
        return results
    except Exception as e:
        return {"error": str(e)}

def honeytoken_status(honeytoken_names):
    try:
        session = create_winrm_session()

        honeytokens_statuses = {}

        for honeytoken in honeytoken_names:
            check_command = config_loader.get_honeytoken_status_check(honeytoken)

            ps_script = f"""
            {PS_ATTACKS_DOT_SOURCE}
            {check_command}
            """
            result = session.run_ps(ps_script)
            
            if result.status_code == 0:
                output = result.std_out.decode('utf-8').strip()
                honeytokens_statuses[honeytoken] = {
                    'enabled': output == '1',
                    'status': 'success'
                }
            else:
                honeytokens_statuses[honeytoken] = {
                    'enabled': False,
                    'status': 'failed',
                    'error': result.std_err.decode('utf-8')
                }

        return honeytokens_statuses

    except Exception as e:
        return {"error": str(e)}


@app.route('/api/execute-attacks', methods=['POST'])
def execute_attacks_route():
    data = request.json
    selected_attack = data.get('attack')
    selected_users = data.get('users', [])
    
    results = execute_attacks(selected_attack, selected_users)
    return jsonify(results)

@app.route('/api/disable-attacks', methods=['POST'])
def disable_attacks_route():
    data = request.json
    selected_attack = data.get('attack')
    selected_users = data.get('users', [])
    
    results = disable_attacks(selected_attack, selected_users)
    return jsonify(results)

@app.route('/api/attack-status', methods=['GET'])
def get_attack_status():
    attack_name = config_loader.get_network_based_attacks() if request.args.get('attack') == 'all' else [request.args.get('attack')]
    
    return jsonify(attack_status(attack_name))

@app.route('/api/user-status', methods=['GET'])
def get_user_status():
    attack_name = config_loader.get_user_based_attacks() if request.args.get('attack') == 'all' else [request.args.get('attack')]
    if request.args.get('user') == 'all':
        names_or_error = _extract_ad_user_names(get_ad_users())
        if isinstance(names_or_error, dict) and names_or_error.get("error"):
            return jsonify(names_or_error), 500
        user_name = names_or_error
    else:
        user_name = [request.args.get('user')]

    return jsonify(user_status(attack_name, user_name))

#Decoys

@app.route('/api/enable-decoys', methods=['POST'])
def enable_decoys_route():
    data = request.json
    decoys = data.get('decoy')
    users = data.get('users', [])
    
    results = enable_decoys(decoys, users)
    return jsonify(results)

@app.route('/api/disable-decoys', methods=['POST'])
def disable_decoys_route():
    data = request.json
    decoys = data.get('decoy')
    users = data.get('users', [])
    
    results = disable_decoys(decoys, users)
    return jsonify(results)

@app.route('/api/decoy-status', methods=['GET'])
def get_decoy_status():
    decoy_name = config_loader.get_network_based_decoys() if request.args.get('decoy') == 'all' else [request.args.get('decoy')]
    
    return jsonify(decoy_status(decoy_name))

@app.route('/api/decoy-user-status', methods=['GET'])
def get_decoy_user_status():
    decoy_name = config_loader.get_user_based_decoys() if request.args.get('decoy') == 'all' else [request.args.get('decoy')]
    if request.args.get('user') == 'all':
        names_or_error = _extract_ad_user_names(get_ad_users())
        if isinstance(names_or_error, dict) and names_or_error.get("error"):
            return jsonify(names_or_error), 500
        user_name = names_or_error
    else:
        user_name = [request.args.get('user')]

    return jsonify(decoy_user_status(decoy_name, user_name))


# CVEs

@app.route('/api/enable-cves', methods=['POST'])
def enable_cves_route():
    data = request.json
    cves = data.get('cve')
    
    results = enable_cves(cves)
    return jsonify(results)

@app.route('/api/disable-cves', methods=['POST'])
def disable_cves_route():
    data = request.json
    cves = data.get('cve')
    
    results = disable_cves(cves)
    return jsonify(results)

@app.route('/api/cve-status', methods=['GET'])
def get_cve_status():
    cve_name = config_loader.get_cves() if request.args.get('cve') == 'all' else [request.args.get('cve')]
    
    return jsonify(cve_status(cve_name))

# Enums

@app.route('/api/enable-enums', methods=['POST'])
def enable_enums_route():
    data = request.json
    enums = data.get('enum')
    
    results = enable_enums(enums)
    return jsonify(results)

@app.route('/api/disable-enums', methods=['POST'])
def disable_enums_route():
    data = request.json
    enums = data.get('enum')
    
    results = disable_enums(enums)
    return jsonify(results)

@app.route('/api/enum-status', methods=['GET'])
def get_enum_status():
    enum_name = config_loader.get_enums() if request.args.get('enum') == 'all' else [request.args.get('enum')]
    
    return jsonify(enum_status(enum_name))

# Old Protocols


@app.route('/api/enable-old-protocols', methods=['POST'])
def enable_old_protocols_route():
    data = request.json
    old_protocols = data.get('oldProtocol')
    
    results = enable_old_protocols(old_protocols)
    return jsonify(results)

@app.route('/api/disable-old-protocols', methods=['POST'])
def disable_old_protocols_route():
    data = request.json
    old_protocols = data.get('oldProtocol')
    
    results = disable_old_protocols(old_protocols)
    return jsonify(results)

@app.route('/api/old-protocol-status', methods=['GET'])
def get_old_protocol_status():
    old_protocol_name = config_loader.get_old_protocols() if request.args.get('oldProtocol') == 'all' else [request.args.get('oldProtocol')]
    
    return jsonify(old_protocol_status(old_protocol_name))

# Honeytokens

@app.route('/api/enable-honeytokens', methods=['POST'])
def enable_honeytokens_route():
    data = request.json
    honeytoken = data.get('honeytoken')
    user = data.get('user')
    
    results = enable_honeytokens(honeytoken, user)
    return jsonify(results)

@app.route('/api/disable-honeytokens', methods=['POST'])
def disable_honeytokens_route():
    data = request.json
    honeytoken = data.get('honeytoken')
    user = data.get('user')
    
    results = disable_honeytokens(honeytoken, user)
    return jsonify(results)

@app.route('/api/honeytoken-status', methods=['GET'])
def get_honeytoken_status():
    honeytoken_name = config_loader.get_honeytokens() if request.args.get('honeytoken') == 'all' else [request.args.get('honeytoken')]
    
    return jsonify(honeytoken_status(honeytoken_name))


@app.route('/api/users', methods=['GET'])
def get_users():
    return jsonify(get_ad_users())


@app.route('/api/siem-url', methods=['GET'])
def get_siem_url():
    """SIEM dashboard URL from server/config/connection.json (field siem_url) or SIEM_URL env."""
    try:
        conn = load_winrm_connection()
        url = (conn.siem_url or "").strip()
        return jsonify({"url": url})
    except Exception as e:
        return jsonify({"url": "", "error": str(e)}), 500


if __name__ == '__main__':
    app.run(debug=False, port=5000)
    