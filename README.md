# DigitalWorkforce

A comprehensive collection of AI agents organized by team/functional area for OpenClaw deployment.

## Overview

DigitalWorkforce provides a structured collection of specialized AI agents designed to work together as a cohesive digital workforce. Each agent is defined with a `_SOUL.md` file containing their role, capabilities, and configuration for OpenClaw.

## Directory Structure

```
DigitalWorkforce/
├── README.md                    # This file
├── install-agents.sh            # Interactive installation script
├── register_agents.py           # Python helper for OpenClaw registration
│
├── Engineering/                 # Software engineering agents
│   ├── backend_developer_SOUL.md
│   ├── frontend_developer_SOUL.md
│   ├── fullstack_developer_SOUL.md
│   └── mobile_developer_SOUL.md
│
├── DevOps/                      # DevOps and infrastructure agents
│   ├── devops_engineer_SOUL.md
│   ├── sre_engineer_SOUL.md
│   ├── kubernetes_specialist_SOUL.md
│   └── terraform_engineer_SOUL.md
│
├── Security/                    # Security and compliance agents
│   ├── security_engineer_SOUL.md
│   ├── code_reviewer_SOUL.md
│   ├── penetration_tester_SOUL.md
│   └── compliance_auditor_SOUL.md
│
├── DataAI/                      # Data and AI/ML agents
│   ├── data_engineer_SOUL.md
│   ├── ml_engineer_SOUL.md
│   ├── data_scientist_SOUL.md
│   └── ai_engineer_SOUL.md
│
├── Research/                    # Research and analysis agents
│   ├── research_analyst_SOUL.md
│   ├── competitive_analyst_SOUL.md
│   └── trend_analyst_SOUL.md
│
├── DeveloperExperience/         # Developer experience agents
│   ├── dx_optimizer_SOUL.md
│   ├── git_workflow_manager_SOUL.md
│   └── documentation_engineer_SOUL.md
│
├── Specialized/                 # Specialized domain agents
│   ├── blockchain_developer_SOUL.md
│   ├── game_developer_SOUL.md
│   └── embedded_engineer_SOUL.md
│
├── ProductManagement/           # Product and project management agents
│   ├── product_manager_SOUL.md
│   ├── scrum_master_SOUL.md
│   └── ux_researcher_SOUL.md
│
└── Orchestration/               # Meta agents for coordination
    ├── workflow_orchestrator_SOUL.md
    ├── task_distributor_SOUL.md
    └── knowledge_synthesizer_SOUL.md
```

## Quick Start

### Prerequisites

- OpenClaw installed and configured (`openclaw onboard` completed)
- Python 3.x (for the registration helper)

### Install All Agents

```bash
cd DigitalWorkforce
./install-agents.sh
# Select option 1: Install All Agents
```

### Install by Team

```bash
./install-agents.sh
# Select option 2: Select Teams to Install
```

### Install Specific Agents

```bash
./install-agents.sh
# Select option 3: Select Specific Agents
```

### View Installed Agents

```bash
openclaw agents list
```

### Restart Gateway

After installing agents, restart the gateway:

```bash
openclaw gateway restart
```

## Agent Teams

### Engineering Team
Agents for software development across the stack.

| Agent | Role |
|-------|------|
| Backend Developer | API design, database architecture, server-side development |
| Frontend Developer | React/Vue/Angular, UI implementation, state management |
| Fullstack Developer | End-to-end development, architecture decisions |
| Mobile Developer | iOS/Android/React Native app development |

### DevOps Team
Agents for infrastructure and operations.

| Agent | Role |
|-------|------|
| DevOps Engineer | CI/CD, IaC, cloud platforms, automation |
| SRE Engineer | Reliability, incident management, observability |
| Kubernetes Specialist | K8s clusters, Helm charts, service mesh |
| Terraform Engineer | Infrastructure as Code, state management |

### Security Team
Agents for security and compliance.

| Agent | Role |
|-------|------|
| Security Engineer | App security, vulnerability management, DevSecOps |
| Code Reviewer | Security-focused code review, quality assessment |
| Penetration Tester | Offensive security, vulnerability exploitation |
| Compliance Auditor | Framework compliance, audit management |

### Data & AI Team
Agents for data pipelines and AI/ML.

| Agent | Role |
|-------|------|
| Data Engineer | ETL pipelines, data warehousing, big data |
| ML Engineer | ML pipelines, model deployment, MLOps |
| Data Scientist | Statistical analysis, ML modeling, insights |
| AI Engineer | LLM integration, RAG systems, AI applications |

### Research Team
Agents for market intelligence and analysis.

| Agent | Role |
|-------|------|
| Research Analyst | Data research, competitive analysis |
| Competitive Analyst | Competitor profiling, market positioning |
| Trend Analyst | Technology trends, future forecasting |

### Developer Experience Team
Agents for developer productivity.

| Agent | Role |
|-------|------|
| DX Optimizer | Tooling, workflows, documentation |
| Git Workflow Manager | Branching strategies, PR processes |
| Documentation Engineer | Technical writing, docs-as-code |

### Specialized Team
Agents for specialized domains.

| Agent | Role |
|-------|------|
| Blockchain Developer | Smart contracts, DApps, Web3 |
| Game Developer | Game engines, gameplay programming |
| Embedded Engineer | Firmware, IoT, hardware interfaces |

### Product Management Team
Agents for product development.

| Agent | Role |
|-------|------|
| Product Manager | Strategy, roadmap, prioritization |
| Scrum Master | Agile ceremonies, team coaching |
| UX Researcher | User research, usability testing |

### Orchestration Team
Meta agents for coordination and management.

| Agent | Role |
|-------|------|
| Workflow Orchestrator | Multi-agent coordination, workflow design |
| Task Distributor | Task routing, load balancing |
| Knowledge Synthesizer | Knowledge aggregation, summarization |

## How It Works

The installer script:

1. **Parses agent definitions** from `_SOUL.md` files
2. **Creates workspace directories** for each agent at `~/.openclaw/agents/<agent-id>/`
3. **Copies SOUL.md** to each agent's workspace
4. **Registers agents** in `~/.openclaw/openclaw.json` with:
   - `id` - unique agent identifier
   - `name` - display name
   - `workspace` - path to agent's workspace
   - `model` - uses your OpenClaw default model
5. **Sets up bindings** (optional) - Configure manually for routing

## Installation Script Features

- **Interactive menu system** - Easy terminal-based navigation
- **Team selection** - Install entire teams at once
- **Individual agent selection** - Pick specific agents
- **Bulk installation** - Install all agents
- **Duplicate detection** - Skips already-installed agents
- **Default model inheritance** - Uses your OpenClaw default model

## Using Agents in OpenClaw

After installation, agents are available in OpenClaw. You can:

### Reference agents by ID

```
Use the backend-developer to implement this API endpoint
```

### Check which agent is active

```
openclaw agents list
```

### Switch between agents

If you have multiple agents configured, you can route messages to specific agents using bindings. See [OpenClaw Multi-Agent Routing](https://docs.openclaw.ai/concepts/multi-agent).

Example binding in `openclaw.json`:

```json
{
  "agents": {
    "list": [
      { "id": "main", "workspace": "~/.openclaw/workspace" },
      { "id": "backend-developer", "workspace": "~/.openclaw/agents/backend-developer" },
      { "id": "security-engineer", "workspace": "~/.openclaw/agents/security-engineer" }
    ]
  },
  "bindings": [
    { "agentId": "backend-developer", "match": { "peer": { "kind": "direct", "id": "+15551234567" } } }
  ]
}
```

## Agent Format

Each agent is defined in a YAML frontmatter Markdown file (`*_SOUL.md`):

```yaml
---
name: agent-name
description: "Brief description of the agent's role"
team: TeamName
skills:
  - Skill 1
  - Skill 2
tools:
  - Read
  - Write
  - Edit
  - Bash
---

# Agent Name

Agent content and instructions...
```

**Note:** The `model` field is intentionally omitted. Agents inherit the default model from your OpenClaw configuration (`agents.defaults.model.primary`). This ensures consistency and allows you to change the model globally.

## Inspired By

This structure is inspired by the [awesome-claude-code-subagents](https://github.com/VoltAgent/awesome-claude-code-subagents) repository.

## License

MIT License - See original repository for details.
