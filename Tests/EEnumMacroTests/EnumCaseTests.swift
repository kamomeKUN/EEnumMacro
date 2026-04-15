import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

#if canImport(EEnumMacroMacros)
import EEnumMacroMacros

private let enumCaseTestMacros: [String: Macro.Type] = [
    "EnumCase": EnumCaseMacro.self,
]
#endif

final class EnumCaseTests: XCTestCase {

    func testSimpleCases_shouldGenerateIsProperties() throws {
        #if canImport(EEnumMacroMacros)
        assertMacroExpansion(
            """
            @EnumCase
            enum UiState {
                case loading
                case success(data: String)
                case error(message: String, code: Int)
            }
            """,
            expandedSource: """
            enum UiState {
                case loading
                case success(data: String)
                case error(message: String, code: Int)

                var isLoading: Bool {
                    if case .loading = self {
                        true
                    } else {
                        false
                    }
                }

                var isSuccess: Bool {
                    if case .success = self {
                        true
                    } else {
                        false
                    }
                }

                var isError: Bool {
                    if case .error = self {
                        true
                    } else {
                        false
                    }
                }
            }
            """,
            macros: enumCaseTestMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }

    func testEnumCaseOnNonEnum_shouldEmitError() throws {
        #if canImport(EEnumMacroMacros)
        assertMacroExpansion(
            """
            @EnumCase
            struct UiState {
                var loading: Bool = false
            }
            """,
            expandedSource: """
            struct UiState {
                var loading: Bool = false
            }
            """,
            diagnostics: [
                DiagnosticSpec(message: "@EnumCase can only be used with enum", line: 1, column: 1)
            ],
            macros: enumCaseTestMacros
        )
        #else
        throw XCTSkip("macros are only supported when running tests for the host platform")
        #endif
    }
}
