// swift-tools-version:5.7
// IPAEditKit: IPAedit's file browser, viewers, editors and IPA packer as a
// library. The IPAedit app compiles these same sources (see project.yml);
// SnoopKit adds this package as a dependency.
import PackageDescription

let package = Package(
    name: "IPAEditKit",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "IPAEditKit", targets: ["IPAEditKit"]),
    ],
    targets: [
        // Capstone 5.0.3 (ARM64 only) plus a small C wrapper.
        .target(
            name: "CCapstone",
            path: "Sources/CCapstone",
            exclude: ["LICENSE.TXT", "LICENSE_LLVM.TXT"],
            publicHeadersPath: "public",
            cSettings: [
                .define("CAPSTONE_HAS_ARM64"),
                .define("CAPSTONE_USE_SYS_DYN_MEM"),
                .headerSearchPath("include"),
            ]
        ),
        .target(
            name: "IPAEditKit",
            dependencies: ["CCapstone"],
            path: "Sources/IPAEditKit"
        ),
    ]
)
