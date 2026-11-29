return {
  {
    "stevearc/overseer.nvim",
    lazy = true,
    cmd = { "OverseerRun", "OverseerToggle", "CompeteTest" },
    keys = {
      { "<Space>tr", "<Cmd>OverseerRun<CR>" },
      { "<Space>tb", "<Cmd>OverseerBuild<CR>" },
      { "<Space>tc", "<Cmd>CompeteTest<CR>", desc = "Run cargo-compete sample tests" },
    },
    opts = {},
    config = function(_, opts)
      local overseer = require("overseer")
      overseer.setup(opts)

      vim.api.nvim_create_user_command("CompeteTest", function()
        local file = vim.api.nvim_buf_get_name(0)
        local root = vim.fs.root(0, "Cargo.toml")
        if
          vim.bo.buftype ~= ""
          or not vim.endswith(file, ".rs")
          or not root
          or not vim.fs.root(root, "compete.toml")
        then
          vim.notify("Open a Rust problem in a cargo-compete project first", vim.log.levels.WARN)
          return
        end
        if vim.fn.executable("cargo") == 0 or vim.fn.executable("cargo-compete") == 0 then
          vim.notify("cargo and cargo-compete must be on PATH", vim.log.levels.ERROR)
          return
        end

        vim.cmd.update()
        local task = overseer.new_task({
          cmd = { "cargo", "compete", "test", "--src", file },
          cwd = root,
        })
        task:start()
        task:open_output("horizontal")
      end, { desc = "Run the current problem's cargo-compete sample tests" })
    end,
  },
}
