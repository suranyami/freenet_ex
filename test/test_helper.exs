# Integration tests need a running Freenet node; they are tagged :node and
# excluded by default so `mix test` works on a machine with no node.
#
#   mix test --include node
#
# See docs/DEV_NODE.md for how to run one.
ExUnit.start(exclude: [:node])
