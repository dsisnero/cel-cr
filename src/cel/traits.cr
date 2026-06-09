module Cel
  # Trait constants (bitmask flags)
  ADDER_TYPE        = 1_u16
  COMPARER_TYPE     = 1_u16 << 1
  CONTAINER_TYPE    = 1_u16 << 2
  DIVIDER_TYPE      = 1_u16 << 3
  FIELD_TESTER_TYPE = 1_u16 << 4
  INDEXER_TYPE      = 1_u16 << 5
  ITERABLE_TYPE     = 1_u16 << 6
  ITERATOR_TYPE     = 1_u16 << 7
  MATCHER_TYPE      = 1_u16 << 8
  MODDER_TYPE       = 1_u16 << 9
  MULTIPLIER_TYPE   = 1_u16 << 10
  NEGATOR_TYPE      = 1_u16 << 11
  RECEIVER_TYPE     = 1_u16 << 12
  SIZER_TYPE        = 1_u16 << 13
  SUBTRACTOR_TYPE   = 1_u16 << 14
  FOLDABLE_TYPE     = 1_u16 << 15

  BOOL_TYPE = CelType.new(
    Kind::Boolean,
    "bool",
    COMPARER_TYPE | NEGATOR_TYPE,
  )

  NULL_TYPE = CelType.simple_type(Kind::NullType, "null_type")

  INT_TYPE = CelType.new(
    Kind::Int,
    "int",
    ADDER_TYPE | COMPARER_TYPE | DIVIDER_TYPE | MODDER_TYPE |
    MULTIPLIER_TYPE | NEGATOR_TYPE | SUBTRACTOR_TYPE,
  )

  UINT_TYPE = CelType.new(
    Kind::UInt,
    "uint",
    ADDER_TYPE | COMPARER_TYPE | DIVIDER_TYPE | MODDER_TYPE |
    MULTIPLIER_TYPE | SUBTRACTOR_TYPE,
  )

  DOUBLE_TYPE = CelType.new(
    Kind::Double,
    "double",
    ADDER_TYPE | COMPARER_TYPE | DIVIDER_TYPE |
    MULTIPLIER_TYPE | NEGATOR_TYPE | SUBTRACTOR_TYPE,
  )

  STRING_TYPE = CelType.new(
    Kind::String,
    "string",
    ADDER_TYPE | COMPARER_TYPE | MATCHER_TYPE |
    RECEIVER_TYPE | SIZER_TYPE,
  )

  BYTES_TYPE = CelType.new(
    Kind::Bytes,
    "bytes",
    ADDER_TYPE | COMPARER_TYPE | SIZER_TYPE,
  )

  OPTIONAL_TYPE = CelType.simple_type(Kind::Opaque, "optional_type")

  DURATION_TYPE = CelType.new(
    Kind::Duration,
    "google.protobuf.Duration",
    ADDER_TYPE | COMPARER_TYPE | NEGATOR_TYPE |
    RECEIVER_TYPE | SUBTRACTOR_TYPE,
  )

  TIMESTAMP_TYPE = CelType.new(
    Kind::Timestamp,
    "google.protobuf.Timestamp",
    ADDER_TYPE | COMPARER_TYPE | RECEIVER_TYPE |
    SUBTRACTOR_TYPE,
  )

  LIST_TYPE = CelType.new(
    Kind::List,
    "list",
    ADDER_TYPE | CONTAINER_TYPE | INDEXER_TYPE |
    ITERABLE_TYPE | SIZER_TYPE,
  )

  MAP_TYPE = CelType.new(
    Kind::Map,
    "map",
    CONTAINER_TYPE | INDEXER_TYPE |
    ITERABLE_TYPE | SIZER_TYPE,
  )
end
