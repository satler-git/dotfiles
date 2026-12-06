return {
  cmd = {
    "jetls",
    "--threads=auto",
    "--",
  },
  filetypes = { "julia" },
  -- JETLS expects an object in the workspace/configuration response.
  settings = vim.empty_dict(),
}
