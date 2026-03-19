#!/usr/bin/env python3
"""
Register DigitalWorkforce agents with OpenClaw configuration.
This script properly modifies openclaw.json to add agents.
"""

import json
import sys
import os
import shutil
from pathlib import Path

def get_default_model(config_path):
    """Extract default model from OpenClaw config."""
    try:
        with open(config_path, 'r') as f:
            config = json.load(f)
        
        # Try to get default model from agents.defaults.model.primary
        defaults = config.get('agents', {}).get('defaults', {})
        primary = defaults.get('model', {}).get('primary', '')
        
        if primary:
            return primary
        
        # Fallback: get first available model from providers
        providers = config.get('models', {}).get('providers', {})
        for provider_name, provider in providers.items():
            models = provider.get('models', [])
            if models:
                return f"{provider_name}/{models[0]['id']}"
        
        return "ollama/qwen3.5:cloud"
    except Exception as e:
        print(f"Warning: Could not determine default model: {e}")
        return "ollama/qwen3.5:cloud"

def parse_agent_file(agent_path):
    """Parse agent SOUL.md file to extract metadata."""
    with open(agent_path, 'r') as f:
        content = f.read()
    
    agent_data = {
        'id': '',
        'name': '',
        'description': '',
        'model': ''
    }
    
    # Parse YAML frontmatter
    if content.startswith('---'):
        parts = content.split('---', 2)
        if len(parts) >= 3:
            frontmatter = parts[1]
            
            for line in frontmatter.split('\n'):
                if ':' in line:
                    key, value = line.split(':', 1)
                    key = key.strip()
                    value = value.strip().strip('"').strip("'")
                    
                    if key == 'name':
                        agent_data['id'] = value
                        agent_data['name'] = value.replace('-', ' ').title()
                    elif key == 'description':
                        agent_data['description'] = value
                    elif key == 'model':
                        agent_data['model'] = value
    
    return agent_data

def register_agent(config_path, agent_data, default_model, openclaw_state):
    """Register a single agent with OpenClaw."""
    agent_id = agent_data['id']
    
    # Create workspace directory for agent
    workspace_dir = Path(openclaw_state) / "agents" / agent_id
    workspace_dir.mkdir(parents=True, exist_ok=True)
    
    # Determine model to use
    agent_model = agent_data.get('model') or default_model
    
    # Load current config
    with open(config_path, 'r') as f:
        config = json.load(f)
    
    # Ensure agents.list exists
    if 'agents' not in config:
        config['agents'] = {}
    if 'list' not in config['agents']:
        config['agents']['list'] = []
    
    # Check if agent already exists
    existing_ids = [a.get('id') for a in config['agents']['list']]
    if agent_id in existing_ids:
        print(f"  ⚠ Agent '{agent_id}' already exists - skipping")
        return False
    
    # Add new agent
    new_agent = {
        'id': agent_id,
        'name': agent_data['name'],
        'workspace': str(workspace_dir),
        'model': agent_model
    }
    
    config['agents']['list'].append(new_agent)
    
    # Write back config
    with open(config_path, 'w') as f:
        json.dump(config, f, indent=2)
    
    print(f"  ✓ Registered: {agent_id} (model: {agent_model})")
    return True

def main():
    if len(sys.argv) < 4:
        print("Usage: register_agents.py <config_path> <agents_dir> <openclaw_state>")
        sys.exit(1)
    
    config_path = sys.argv[1]
    agents_dir = sys.argv[2]
    openclaw_state = sys.argv[3]
    
    if not os.path.exists(config_path):
        print(f"Error: Config not found: {config_path}")
        sys.exit(1)
    
    # Get default model
    default_model = get_default_model(config_path)
    print(f"Using default model: {default_model}")
    print()
    
    # Backup config
    backup_path = config_path + '.backup'
    shutil.copy2(config_path, backup_path)
    
    # Find and register all agents
    total = 0
    registered = 0
    
    for team_dir in Path(agents_dir).iterdir():
        if team_dir.is_dir():
            team_name = team_dir.name
            print(f"📁 {team_name}")
            
            for agent_file in team_dir.glob('*_SOUL.md'):
                total += 1
                agent_data = parse_agent_file(agent_file)
                
                if agent_data['id']:
                    if register_agent(config_path, agent_data, default_model, openclaw_state):
                        registered += 1
            print()
    
    print(f"Complete! Registered {registered} of {total} agents.")
    print()
    print("Next steps:")
    print("  1. Run 'openclaw agents list' to verify")
    print("  2. Run 'openclaw gateway restart' to apply changes")

if __name__ == '__main__':
    main()
