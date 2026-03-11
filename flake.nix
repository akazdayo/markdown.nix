{
  description = "Pure Nix Markdown DSL";

  outputs = _: {
    lib = import ./markdown.nix { };
  };
}
