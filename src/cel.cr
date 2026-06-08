# cel-cr: Common Expression Language for Crystal
#
# Usage:
#   require "cel"
#
#   program = Cel::Program.compile("1 + 2")
#   result = program.execute(Cel::Context.default)

require "./cel-cr"
require "./cel/parser/cel_parser"
