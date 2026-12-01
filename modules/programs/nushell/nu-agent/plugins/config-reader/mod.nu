def plugin_manifest [] {
    {
        name: "config-reader"
        version: "0.1.0"
        capabilities: ["tool"]
        tools: [
            {
                name: "read-config"
                description: "Read the resolved configuration."
                parameters: { type: "object" properties: {} }
            }
        ]
    }
}

def read-config [] {
    agent-config
}
