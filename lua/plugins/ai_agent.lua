-- ~/.config/nvim/lua/plugins/ai_agent.lua
-- CodeCompanion: on-demand AI chat / inline edits. Nothing runs unless you press a key (no ghost text).
-- Picks the first provider it finds a key for: ANTHROPIC_API_KEY > OPENAI_API_KEY > GEMINI_API_KEY >
-- OPENROUTER_API_KEY, else local Ollama. Switch per chat with `ga` inside the chat buffer.

local function default_adapter()
  if os.getenv("ANTHROPIC_API_KEY") then return "anthropic" end
  if os.getenv("OPENAI_API_KEY") then return "openai" end
  if os.getenv("GEMINI_API_KEY") then return "gemini" end
  if os.getenv("OPENROUTER_API_KEY") then return "openrouter" end
  return "ollama"
end

return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionCmd", "CodeCompanionActions" },
    keys = {
      { "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "v" }, desc = "Toggle AI chat" },
      { "<leader>ac", "<cmd>CodeCompanion<cr>", mode = { "n", "v" }, desc = "Inline AI edit" },
      { "<leader>ae", "<cmd>CodeCompanion /explain<cr>", mode = "v", desc = "Explain selection" },
      { "<leader>ap", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "AI action palette" },
      { "<leader>ad", "<cmd>CodeCompanionChat Add<cr>", mode = "v", desc = "Add selection to chat" },
    },
    opts = function()
      local adapter = default_adapter()
      return {
        display = {
          chat = { window = { layout = "vertical", width = 0.35, border = "rounded" } },
          action_palette = { provider = "telescope" },
        },
        interactions = {
          chat = { adapter = adapter, roles = { llm = "CodeCompanion", user = "You" } },
          inline = { adapter = adapter },
          cmd = { adapter = adapter },
        },
        adapters = {
          http = {
            -- Local: Ollama (OLLAMA_HOST overrides the URL)
            ollama = function()
              return require("codecompanion.adapters").extend("ollama", {
                schema = {
                  model = { default = "qwen2.5-coder:latest" },
                  num_ctx = { default = 32768 },
                },
              })
            end,
            -- Local: llama.cpp server (LLAMACPP_URL overrides the URL); use with `ga` in a chat
            llamacpp = function()
              return require("codecompanion.adapters").extend("openai_compatible", {
                env = {
                  url = os.getenv("LLAMACPP_URL") or "http://127.0.0.1:8000",
                  api_key = "TERM",
                  chat_url = "/v1/chat/completions",
                },
              })
            end,
            -- anthropic / openai / gemini / openrouter: built-in adapters with current default
            -- models; they read their *_API_KEY environment variables on their own.
          },
        },
      }
    end,
  },
}
