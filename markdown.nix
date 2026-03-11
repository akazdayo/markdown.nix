{ }:
let
  concat = builtins.concatStringsSep;

  isNode = value: builtins.isAttrs value && value ? __type;

  ensureTrailingNewline =
    text:
    let
      length = builtins.stringLength text;
    in
    if length > 0 && builtins.substring (length - 1) 1 text == "\n" then text else text + "\n";

  renderInline =
    value:
    if builtins.isString value then
      value
    else if !isNode value then
      throw "markdown.nix: expected a string or inline node"
    else if value.__type == "strong" then
      "**${renderInlines value.content}**"
    else
      throw "markdown.nix: unsupported inline node `${value.__type}`";

  renderInlines =
    value:
    if builtins.isList value then concat "" (builtins.map renderInline value) else renderInline value;

  renderBlock =
    value:
    if builtins.isString value then
      value
    else if !isNode value then
      throw "markdown.nix: expected a string or block node"
    else if value.__type == "h1" then
      "# ${renderInlines value.content}"
    else if value.__type == "h2" then
      "## ${renderInlines value.content}"
    else if value.__type == "p" then
      renderInlines value.content
    else if value.__type == "ul" then
      concat "\n" (builtins.map (item: "- ${renderInlines item}") value.items)
    else if value.__type == "codeBlock" then
      let
        language = if value.language == "" then "" else value.language;
      in
      "```" + language + "\n" + ensureTrailingNewline value.code + "```"
    else
      throw "markdown.nix: unsupported block node `${value.__type}`";
in
{
  h1 = content: {
    __type = "h1";
    inherit content;
  };

  h2 = content: {
    __type = "h2";
    inherit content;
  };

  p = content: {
    __type = "p";
    inherit content;
  };

  strong = content: {
    __type = "strong";
    inherit content;
  };

  ul = items: {
    __type = "ul";
    inherit items;
  };

  codeBlock = language: code: {
    __type = "codeBlock";
    inherit language code;
  };

  render = blocks: concat "\n\n" (builtins.map renderBlock blocks) + "\n";
}
