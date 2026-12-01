def plugin_manifest [] {
    {
        name: "lifecycle"
        version: "0.1.0"
        capabilities: ["on_agent_started" "on_turn_completed" "on_agent_stopped"]
        tools: []
    }
}

def on_agent_started [context] {
    log info $"lifecycle: started in ($context.cwd)"
}

def on_turn_completed [context] {
    log info $"lifecycle: turn complete in ($context.cwd)"
}

def on_agent_stopped [context] {
    log info $"lifecycle: stopped in ($context.cwd)"
}
