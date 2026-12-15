# Used by "mix format"
# The wire codec is generated; formatting it would create diff noise against
# every regeneration, so it is deliberately excluded.
[
  inputs: [
    "{mix,.formatter}.exs",
    "{config,test}/**/*.{ex,exs}",
    "lib/*.ex",
    "lib/freenet_ex/*.ex"
  ],
  plugins: [Styler]
]
