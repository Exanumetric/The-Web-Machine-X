package;

// ---------------------------------------------------------------------------
// The Web Machine X — Haxe Module Model
// Demonstrates: pointer-like cell references, encapsulation, inheritance,
// polymorphism, custom enumerator, and algorithmic complexity metadata.
// ---------------------------------------------------------------------------

enum ModuleStage {
	MilestoneReached;
	Active;
	Added;
}

typedef ComplexityProfile = {
	var timeComplexity : String;
	var spaceComplexity : String;
	var notes : String;
}

// Pointer-like wrapper around a mutable slot using a closure pair (read / write).
// Avoids raw unsafe memory manipulation while preserving indirection semantics.
class Pointer<T> {
	public var address(default, null) : String;
	private var getter : Void -> T;
	private var setter : T -> Void;

	public function new(address : String, initial : T) {
		this.address = address;
		var value : T = initial;
		this.getter = function() : T return value;
		this.setter = function(next : T) : Void value = next;
	}

	public function deref() : T {
		return getter();
	}

	public function store(next : T) : T {
		setter(next);
		return next;
	}

	public function rebind(nextAddress : String) : Void {
		this.address = nextAddress;
	}
}

interface IExecutable {
	public function execute(input : String) : String;
	public function describe() : String;
	public function getComplexity() : ComplexityProfile;
}

// Base class providing shared encapsulation and inheritance hooks
class ModuleBase implements IExecutable {
	private var _name : String;
	private var _language : String;
	private var _stage : ModuleStage;
	private var _runCountPtr : Pointer<Int>;
	private var _complexity : ComplexityProfile;

	public function new(
		name : String,
		language : String,
		stage : ModuleStage,
		complexity : ComplexityProfile,
		ptrAddress : String
	) {
		this._name = name;
		this._language = language;
		this._stage = stage;
		this._complexity = complexity;
		this._runCountPtr = new Pointer<Int>(ptrAddress, 0);
	}

	public function getName() : String {
		return _name;
	}

	public function getLanguage() : String {
		return _language;
	}

	public function getStage() : ModuleStage {
		return _stage;
	}

	public function getRunCount() : Int {
		return _runCountPtr.deref();
	}

	public function getPointerAddress() : String {
		return _runCountPtr.address;
	}

	public function getComplexity() : ComplexityProfile {
		return _complexity;
	}

	private function recordRun() : Int {
		return _runCountPtr.store(_runCountPtr.deref() + 1);
	}

	// Polymorphic hook overridden by subclasses
	public function execute(input : String) : String {
		var runs = recordRun();
		return '[$_language/$_name run #$runs @ ${_runCountPtr.address}]$input';
	}

	public function describe() : String {
		return '$_name ($_language, stage:$_stage) | Time: ${_complexity.timeComplexity}, Space:${_complexity.spaceComplexity}';
	}
}

// Subclass 1: Runtime / Logic modules (Bash, Fortran, BASIC, OCaml, Perl, Racket)
class RuntimeModule extends ModuleBase {
	private var _entrypoint : String;

	public function new(
		name : String,
		language : String,
		stage : ModuleStage,
		entrypoint : String,
		complexity : ComplexityProfile,
		ptrAddress : String
	) {
		super(name, language, stage, complexity, ptrAddress);
		this._entrypoint = entrypoint;
	}

	override public function execute(input : String) : String {
		var runs = recordRun();
		return '[Runtime:${getLanguage()}:$_entrypoint #$runs] processed "$input"';
	}

	override public function describe() : String {
		return super.describe() + ' | Entry: $_entrypoint';
	}
}

// Subclass 2: Markup / Template / Style modules (HTML, CSS, EJS, Haxe)
class TemplateModule extends ModuleBase {
	private var _targetExtension : String;

	public function new(
		name : String,
		language : String,
		stage : ModuleStage,
		targetExtension : String,
		complexity : ComplexityProfile,
		ptrAddress : String
	) {
		super(name, language, stage, complexity, ptrAddress);
		this._targetExtension = targetExtension;
	}

	override public function execute(input : String) : String {
		var runs = recordRun();
		return '[Render:${getLanguage()} ->$_targetExtension #$runs]$input';
	}

	override public function describe() : String {
		return super.describe() + ' | Ext: $_targetExtension';
	}
}

// Custom enumerator implementing Haxe's standard Iterator<ModuleBase> protocol
class ModuleEnumerator {
	private var items : Array<ModuleBase>;
	private var index : Int;

	public function new(items : Array<ModuleBase>) {
		this.items = items;
		this.index = 0;
	}

	public function hasNext() : Bool {
		return index < items.length;
	}

	public function next() : ModuleBase {
		var current = items[index];
		index++;
		return current;
	}
}

class AlphaNum {
	static function buildStack() : Array<ModuleBase> {
		return [
			new RuntimeModule(
				"shell-runner",
				"Bash",
				MilestoneReached,
				"wmx_rel_1100",
				{ timeComplexity: "O(n)", spaceComplexity: "O(1)", notes: "Linear script scan" },
				"0x0100"
			),
			new TemplateModule(
				"core-markup",
				"HTML",
				Active,
				".html",
				{ timeComplexity: "O(n)", spaceComplexity: "O(n)", notes: "Tree/node emission" },
				"0x0104"
			),
			new TemplateModule(
				"core-styles",
				"CSS",
				Active,
				".css",
				{ timeComplexity: "O(n)", spaceComplexity: "O(n)", notes: "Rule cascade pass" },
				"0x0108"
			),
			new RuntimeModule(
				"numeric-kernel",
				"Fortran",
				Active,
				"square_check",
				{ timeComplexity: "O(1)", spaceComplexity: "O(1)", notes: "Fixed arithmetic check" },
				"0x010C"
			),
			new RuntimeModule(
				"classic-control",
				"BASIC",
				Added,
				"main_line",
				{ timeComplexity: "O(n)", spaceComplexity: "O(1)", notes: "Sequential line step" },
				"0x0110"
			),
			new RuntimeModule(
				"typed-core",
				"OCaml",
				Added,
				"eval_expr",
				{ timeComplexity: "O(n log n)", spaceComplexity: "O(n)", notes: "Typed AST pass" },
				"0x0114"
			),
			new RuntimeModule(
				"stream-filter",
				"Perl",
				Added,
				"match_stream",
				{ timeComplexity: "O(n)", spaceComplexity: "O(1)", notes: "Regex line scan" },
				"0x0118"
			),
			new TemplateModule(
				"portable-layer",
				"Haxe",
				Added,
				".hx",
				{ timeComplexity: "O(n)", spaceComplexity: "O(n)", notes: "Cross-platform code generation" },
				"0x011C"
			)
		];
	}

	public static function main() : Void {
		var modules = buildStack();
		var enumerator = new ModuleEnumerator(modules);
		while (enumerator.hasNext()) {
			var module = enumerator.next();
			trace(module.describe());
			trace(module.execute("sample input"));
		}
	}
}