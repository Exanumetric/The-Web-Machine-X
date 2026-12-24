###
===== WMX COFFEESCRIPT SHOWCASE =====
The Web Machine X - CoffeeScript Showcase
Author: Exanumetric
Target: WMX v0.3 (Multi-Language Software Ecosystem)
###

# ===== CONSTANTS & CONFIG =====
WMX_VERSION = "0.4"
WMX_AUTHOR  = "Exanumetric"
WMX_MACHINE = "John McDortney"
WMX_OS      = "Fedora Linux"

WMX_STATES =
  IDLE:    0
  RUNNING: 1
  PAUSED:  2
  DONE:    3

WMX_BANNER = ->
  console.log "=============================================="
  console.log "  The Web Machine X v#{WMX_VERSION} - CoffeeScript Showcase"
  console.log "  Author: #{WMX_AUTHOR} | Host: #{WMX_MACHINE} (#{WMX_OS})"
  console.log "=============================================="

# ===== BASIC TYPES & VARIABLES =====
basicTypesDemo = ->
  integerVal  = 42
  floatVal    = 3.141592653589793
  textVal     = "CoffeeScript compiles cleanly to JS"
  boolVal     = yes # or true
  isDisabled  = no  # or false
  nothingVal  = null
  undefVal    = undefined
  regexVal    = /^WMX-v\d+\.\d+$/i
  console.log "Types initialized:", { integerVal, floatVal, boolVal, matches: regexVal.test "WMX-v0.3" }

# ===== OPERATORS & EXISTENTIAL LOGIC =====
operatorsDemo = ->
  a = 21
  b = 6
  console.log "sum=#{a + b} diff=#{a - b} prod=#{a * b} quot=#{Math.floor a / b} rem=#{a % b}"

  # Existential operator (?)
  config = null
  config ?= { theme: "matte-black", trackpoint: on }
  console.log "Existential default:", config?.theme, "| trackpoint:", config?.trackpoint

  # Chained comparisons
  temp = 48
  console.log "Thermals nominal?", 30 <= temp <= 75

# ===== FUNCTIONS & DEFAULT PARAMETERS =====
addValues      = (a, b) -> a + b
multiplyValues = (a, b) -> a * b
squareValue    = (x) -> x * x
cubeValue      = (x) -> x * x * x
isEven         = (n) -> n % 2 is 0
isOdd          = (n) -> n % 2 isnt 0

powerInteger = (base, exp = 2) ->
  return 0 if exp < 0
  result = 1
  result *= base for [0...exp]
  result

factorial = (n) ->
  return 0 if n < 0
  return 1 if n <= 1
  acc = 1
  acc *= i for i in [2..n]
  acc

fibonacci = (n) ->
  return 0 if n <= 0
  [a, b] = [0, 1]
  [a, b] = [b, a + b] for [1...n]
  b

# ===== SPLATS, DESTRUCTURING & COMPREHENSIONS =====
splatsAndComprehensionsDemo = ->
  sumAll = (nums...) ->
    total = 0
    total += n for n in nums
    total

  console.log "sumAll(4, 8, 15, 16, 23) =", sumAll 4, 8, 15, 16, 23

  # Array destructuring
  entries = ["Assembly", "Fortran", "Haskell", "Rust", "HolyC", "Octave"]
  [first, second, middle..., last] = entries
  console.log "First: #{first}, Second: #{second}, Middle: #{middle.length}, Last: #{last}"

  # List comprehensions with filter
  squaresOfEvens = (x * x for x in [1..12] when x % 2 is 0)
  console.log "Even squares (1..12):", squaresOfEvens

  # Object comprehension
  entryLengths = {}
  entryLengths[lang] = lang.length for lang in entries
  console.log "Entry lengths:", entryLengths

# ===== CLASSES & INHERITANCE =====
class WmxEntry
  constructor: (@name, @category, @version = "0.3") ->
    @status = WMX_STATES.IDLE

  activate: ->
    @status = WMX_STATES.RUNNING
    "#{@name} [#{@category}] -> RUNNING"

  describe: ->
    "#{@name} (v#{@version}) | Category: #{@category}"

class SystemsEntry extends WmxEntry
  constructor: (name, @runtime, version = "0.3") ->
    super name, "Systems", version

  describe: ->
    "#{super()} | Runtime: #{@runtime}"

class WmxRegistry
  constructor: (@owner = WMX_AUTHOR) ->
    @entries = []

  register: (entry) ->
    @entries.push entry
    this # method chaining

  findByCategory: (category) ->
    (e for e in @entries when e.category is category)

  count: ->
    @entries.length

  report: ->
    console.log "--- WMX Registry (#{@count()} entries by #{@owner}) ---"
    console.log "  * #{e.describe()}" for e in @entries

# ===== ALGORITHMS =====
isPrime = (n) ->
  return no if n < 2
  d = 2
  while d * d <= n
    return no if n % d is 0
    d++
  yes

gcd = (a, b) ->
  while b isnt 0
    [a, b] = [b, a % b]
  Math.abs a

bubbleSort = (arr) ->
  copy = arr.slice()
  n = copy.length
  for i in [0...n]
    for j in [0...(n - i - 1)]
      if copy[j] > copy[j + 1]
        [copy[j], copy[j + 1]] = [copy[j + 1], copy[j]]
  copy

binarySearch = (sortedArr, target) ->
  low = 0
  high = sortedArr.length - 1
  while low <= high
    mid = Math.floor (low + high) / 2
    val = sortedArr[mid]
    return mid if val is target
    if val < target then low = mid + 1 else high = mid - 1
  -1

reverseArray = (arr) ->
  copy = arr.slice()
  left = 0
  right = copy.length - 1
  while left < right
    [copy[left], copy[right]] = [copy[right], copy[left]]
    left++
    right--
  copy

# ===== SELF-TEST SUITE =====
assertEqual = (label, actual, expected) ->
  if actual is expected
    console.log "  [PASS] #{label}: #{actual}"
  else
    console.error "  [FAIL] #{label}: got #{actual}, expected #{expected}"

runTests = ->
  console.log "--- Running WMX CoffeeScript Tests ---"
  assertEqual "addValues(2, 3)",       addValues(2, 3), 5
  assertEqual "multiplyValues(6, 7)",  multiplyValues(6, 7), 42
  assertEqual "squareValue(9)",        squareValue(9), 81
  assertEqual "cubeValue(3)",          cubeValue(3), 27
  assertEqual "powerInteger(2, 10)",   powerInteger(2, 10), 1024
  assertEqual "factorial(5)",          factorial(5), 120
  assertEqual "fibonacci(10)",         fibonacci(10), 55
  assertEqual "isPrime(29)",           isPrime(29), yes
  assertEqual "isPrime(21)",           isPrime(21), no
  assertEqual "gcd(48, 18)",           gcd(48, 18), 6

  sample = [23, 4, 16, 8, 15, 42]
  sorted = bubbleSort sample
  assertEqual "binarySearch(16)",      binarySearch(sorted, 16), 3
  assertEqual "reverseArray head",     reverseArray(sorted)[0], 42

# ===== ENTRY POINT =====
wmxCoffeeScriptShowcase = ->
  WMX_BANNER()
  basicTypesDemo()
  operatorsDemo()
  splatsAndComprehensionsDemo()

  registry = new WmxRegistry WMX_AUTHOR
  registry
    .register new SystemsEntry "C", "ELF / native"
    .register new SystemsEntry "Rust", "ELF / native"
    .register new SystemsEntry "HolyC", "TempleOS / hybrid"
    .register new WmxEntry "Octave", "Scientific"
    .register new WmxEntry "CoffeeScript", "Transpiled Web"
  registry.report()

  runTests()
  console.log "CoffeeScript showcase finished."

wmxCoffeeScriptShowcase()
### Ended ###
