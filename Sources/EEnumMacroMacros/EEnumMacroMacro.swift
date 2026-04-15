import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

@main
struct EEnumMacroPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        EnumCaseMacro.self,
        EnumValueMacro.self,
    ]
}
