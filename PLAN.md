# Implementation Plan

## Goal

Implement the shopping-cart package while preserving its published APIs and the required separation into `CartDomain`, `CatalogData`, and `ShoppingApp`.

## Completed steps

1. Updated `Package.swift` so the module dependencies match the assignment:
   `CartDomain` has no dependencies, `CatalogData` depends on `CartDomain`, and
   `ShoppingApp` depends on both modules
2. Implemented the domain model in `CartDomain`:
   adding products, incrementing quantities, removing products, preserving the
   required order, validating invalid products, and calculating the subtotal
   with overflow checks
3. Implemented the optional checkout discount calculation and validation
4. Implemented `LocalCatalog` and `RemoteCatalog` to decode product arrays
   from JSON. `RemoteCatalog` uses the injected fetch closure once per load
5. Implemented `Shop` with `.idle`, `.loading`, `.loaded`, and `.failed`
   catalog states, plus add and remove actions for the cart
6. Added tests for cart ordering, invalid operations, catalog decoding, remote
   fetch count, shop failure, cart persistence across reload, and discounts
7. Improved the optional `ShopDemo` SwiftUI screen so the catalog and cart are
   easier to explore visually
8. Verified the package with `swift test`: 7 XCTest tests passed with zero
   failures on 2026-12-06

## Final submission steps

1. Review the staged changes with `git status`
2. Commit the implementation and tests
3. Push the `main` branch to the public repository
4. Submit the repository URL and the full commit SHA from `git rev-parse HEAD`
