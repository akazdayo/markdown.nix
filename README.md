# markdown.nix

Pure Nix Markdown DSL.

This library provides a small set of constructors for building Markdown documents in Nix and rendering them to a string.

## What it supports

- Headings: `h1`, `h2`
- Paragraphs: `p`
- Inline strong text: `strong`
- Unordered lists: `ul`
- Fenced code blocks: `codeBlock`
- Full document rendering: `render`

## Usage

Import the library directly:

```nix
let
  md = import ./markdown.nix { };
in
md.render [
  (md.h1 "markdown.nix")
  (md.p [
    "Build Markdown in "
    (md.strong "pure Nix")
    "."
  ])
  (md.h2 "Features")
  (md.ul [
    "Small API surface"
    "Composable document structure"
    "String output"
  ])
  (md.codeBlock "nix" ''
    md.render [
      (md.p "Hello from Nix")
    ]
  '')
]
```

Output:

````markdown
# markdown.nix

Build Markdown in **pure Nix**.

## Features

- Small API surface
- Composable document structure
- String output

```nix
md.render [
  (md.p "Hello from Nix")
]
```
````

## Flake output

If you use this repository as a flake, the library is exposed as `lib`:

```nix
{
  inputs.markdown.url = "path:/path/to/markdown.nix";

  outputs = { self, markdown, ... }:
    let
      md = markdown.lib;
    in {
      # use md.render here
    };
}
```

In this repository, that output is defined in `flake.nix`.

## API

### Block constructors

- `h1 content`
- `h2 content`
- `p content`
- `ul items`
- `codeBlock language code`

### Inline constructor

- `strong content`

### Rendering

- `render blocks` renders a list of block nodes into Markdown text with a trailing newline.

## Content model

- Strings are accepted directly as inline content.
- Paragraphs and headings can contain either a string or a list mixing strings and inline nodes.
- Lists take a list of inline values.
- Unknown node types raise an error during rendering.

## Development

This project currently consists of:

- `markdown.nix`: DSL constructors and renderer
- `flake.nix`: flake wrapper exposing the library as `lib`
