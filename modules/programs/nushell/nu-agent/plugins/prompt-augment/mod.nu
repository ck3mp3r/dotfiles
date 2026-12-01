def plugin_manifest [] {
    {
        name: "prompt-augment"
        version: "0.1.0"
        capabilities: ["on_prompt"]
        tools: []
    }
}

def on_prompt [context] {
    "Remember to be concise and prefer the tools you have."
}
