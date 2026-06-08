module Cel
  struct CelType
    getter kind : Kind
    getter parameters : Array(CelType)
    getter runtime_type_name : String
    getter trait_mask : UInt16

    def initialize(@kind : Kind, @runtime_type_name : String, @trait_mask : UInt16 = 0_u16, parameters : Array(CelType)? = nil)
      @parameters = parameters || [] of CelType
    end

    def self.simple_type(kind : Kind, name : String) : CelType
      new(kind, name)
    end

    def self.new_list_type(param : CelType) : CelType
      new(Kind::List, "list", parameters: [param])
    end

    def self.new_map_type(key_param : CelType, val_param : CelType) : CelType
      new(Kind::Map, "map", parameters: [key_param, val_param])
    end

    def self.new_opaque_type(name : String) : CelType
      new(Kind::Opaque, name)
    end

    def has_trait?(t : UInt16) : Bool
      (@trait_mask & t) == t
    end
  end
end
