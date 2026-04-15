import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacros

/// `@EnumCase` マクロの実装
/// enum の各ケースに対して `isX: Bool` 形式の computed property を生成する
public struct EnumCaseMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard declaration.is(EnumDeclSyntax.self) else {
            let error = MacroExpansionErrorMessage("@EnumCase can only be used with enum")
            context.diagnose(Diagnostic(node: node, message: error))
            return []
        }

        let enumDecl = declaration.as(EnumDeclSyntax.self)!

        let caseNames: [String] = enumDecl.memberBlock.members
            .compactMap { member in member.decl.as(EnumCaseDeclSyntax.self) }
            .flatMap { caseDecl in caseDecl.elements.map { element in element.name.text } }

        return caseNames.map { name in
            let propertyName = "is" + name.prefix(1).uppercased() + name.dropFirst()
            return """
                var \(raw: propertyName): Bool { if case .\(raw: name) = self { true } else { false } }
                """
        }
    }
}
