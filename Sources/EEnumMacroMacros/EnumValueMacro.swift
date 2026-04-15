import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacros

/// `@EnumValue` マクロの実装
/// associated value を持つケースに対して Optional の computed property を生成する
public struct EnumValueMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard declaration.is(EnumDeclSyntax.self) else {
            let error = MacroExpansionErrorMessage("@EnumValue can only be used with enum")
            context.diagnose(Diagnostic(node: node, message: error))
            return []
        }

        guard let enumDecl = declaration.as(EnumDeclSyntax.self) else { return [] }

        var properties: [DeclSyntax] = []

        for member in enumDecl.memberBlock.members {
            guard let caseDecl = member.decl.as(EnumCaseDeclSyntax.self) else { continue }

            for element in caseDecl.elements {
                guard let paramList = element.parameterClause?.parameters, !paramList.isEmpty else { continue }

                let caseName = element.name.text

                for (index, param) in paramList.enumerated() {
                    let typeName = param.type.trimmedDescription

                    let externalLabel = param.firstName?.text
                    let internalLabel = param.secondName?.text ?? externalLabel

                    let propertyName: String
                    if let label = externalLabel, label != "_" {
                        propertyName = caseName + label.prefix(1).uppercased() + label.dropFirst()
                    } else {
                        propertyName = caseName
                    }

                    let bindingName = internalLabel ?? "value"
                    let patternArgs = paramList.enumerated().map { i, _ in
                        i == index ? "let \(bindingName)" : "_"
                    }.joined(separator: ", ")

                    let property: DeclSyntax = """
                    var \(raw: propertyName): \(raw: typeName)? {
                        guard case .\(raw: caseName)(\(raw: patternArgs)) = self else { return nil }
                        return \(raw: bindingName)
                    }
                    """
                    properties.append(property)
                }
            }
        }

        return properties
    }
}
