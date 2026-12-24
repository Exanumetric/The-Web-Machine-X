# ============================================================
# THE WEB MACHINE X
# CRYSTAL SYSTEM MODULE
# Developer: Exanumetric
# ============================================================

# ------------------------------------------------------------
# 1. INHERITANCE + POLYMORPHISM
# ------------------------------------------------------------

abstract class WMXComponent
  getter name : String

  def initialize(@name : String)
  end

  abstract def execute : String
end

class WMXCore < WMXComponent
  def execute : String
    "WMX Core initialized."
  end
end

class WMXMemory < WMXComponent
  def execute : String
    "WMX Memory subsystem initialized."
  end
end

class WMXNetwork < WMXComponent
  def execute : String
    "WMX Network subsystem initialized."
  end
end

# ------------------------------------------------------------
# 2. ENCAPSULATION
# ------------------------------------------------------------

class WMXRegistry
  @languages = [] of String

  def add_language(language : String)
    unless @languages.includes?(language)
      @languages << language
    end
  end

  def count : Int32
    @languages.size
  end

  def display
    puts "\nLANGUAGE REGISTRY"

    @languages.each_with_index do |language, index|
      puts "#{index + 1}. #{language}"
    end
  end
end

# ------------------------------------------------------------
# 3. BINARY REPRESENTATION
# ------------------------------------------------------------

def binary_representation(number : UInt32) : String
  number.to_s(2)
end

# ------------------------------------------------------------
# 4. HEXADECIMAL REPRESENTATION
# ------------------------------------------------------------

def hexadecimal_representation(number : UInt32) : String
  number.to_s(16).upcase
end

# ------------------------------------------------------------
# 5. POINTER DEMONSTRATION
# ------------------------------------------------------------

def pointer_demo
  puts "\nPOINTER DEMONSTRATION"

  # Allocate a byte buffer.
  buffer = Bytes.new(4)

  # Obtain a pointer to the buffer.
  pointer = buffer.to_unsafe

  # Write through the pointer.
  pointer[0] = 0x41_u8
  pointer[1] = 0x42_u8
  pointer[2] = 0x43_u8
  pointer[3] = 0x44_u8

  puts "Pointer address: #{pointer}"
  puts "Pointer values:"

  4.times do |index|
    puts "Byte #{index}: #{pointer[index]}"
  end
end

# ------------------------------------------------------------
# 6. ALGORITHM COMPLEXITY: LINEAR SEARCH
# ------------------------------------------------------------

def linear_search(values : Array(Int32), target : Int32) : Int32
  values.each_with_index do |value, index|
    if value == target
      return index
    end
  end

  -1
end

# ------------------------------------------------------------
# 7. ALGORITHM COMPLEXITY: BINARY SEARCH
# ------------------------------------------------------------

def binary_search(values : Array(Int32), target : Int32) : Int32
  low = 0
  high = values.size - 1

  while low <= high
    middle = low + (high - low) // 2

    if values[middle] == target
      return middle
    elsif values[middle] < target
      low = middle + 1
    else
      high = middle - 1
    end
  end

  -1
end

# ------------------------------------------------------------
# 8. MAIN PROGRAM
# ------------------------------------------------------------

def main
  puts "========================================"
  puts "       The Web Machine X v0.4"
  puts "       CRYSTAL SYSTEM MODULE"
  puts "========================================"

  puts "\n[1] COMPONENT POLYMORPHISM"

  components = [] of WMXComponent

  components << WMXCore.new("Core")
  components << WMXMemory.new("Memory")
  components << WMXNetwork.new("Network")

  components.each do |component|
    puts "#{component.name}: #{component.execute}"
  end

  puts "\n[2] ENCAPSULATION"

  registry = WMXRegistry.new

  registry.add_language("Crystal")
  registry.add_language("OCaml")
  registry.add_language("BASIC")
  registry.add_language("Perl")

  registry.display
  puts "Registered: #{registry.count}"

  puts "\n[3] BINARY"

  number = 42_u32

  puts "Decimal: #{number}"
  puts "Binary:  #{binary_representation(number)}"

  puts "\n[4] HEXADECIMAL"

  puts "Decimal: #{number}"
  puts "Hex:     0x#{hexadecimal_representation(number)}"

  puts "\n[5] POINTER"

  pointer_demo

  puts "\n[6] ALGORITHM COMPLEXITY"

  data = [10, 20, 30, 40, 50, 60, 70, 80]

  target = 60

  linear_result = linear_search(data, target)
  binary_result = binary_search(data, target)

  puts "Target: #{target}"
  puts "Linear search index: #{linear_result}"
  puts "Binary search index: #{binary_result}"

  puts "\nComplexity analysis:"
  puts "Linear search: O(n)"
  puts "Binary search: O(log n)"
  puts "Pointer access: O(1)"
  puts "Registry insertion: O(n) worst case"

  puts "\n========================================"
  puts "WMX CRYSTAL MODULE COMPLETED"
  puts "========================================"
end

main
