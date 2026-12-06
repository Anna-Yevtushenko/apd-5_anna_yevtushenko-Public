# Implementation Plan

## Goal

Build a shopping-cart package with three modules: `CartDomain`, `CatalogData` and `ShoppingApp`

## What was done

1. Fixed the module dependencies in `Package.swift`
2. Built the cart logic: add, remove, quantity, order, validation and subtotal
3. Added overflow checks and the bonus discount calculation
4. Added local JSON loading and injected remote loading for the catalog
5. Added shop states: `.idle`, `.loading`, `.loaded` and `.failed`
6. Added tests for cart rules, catalog loading, errors, reload and discounts
7. Improved the optional `ShopDemo` screen to make the app easier to view
8. Ran `swift test`: 7 tests passed with zero failures on 2026-12-06

## Before submission

1. Check changes with `git status`
2. Commit the implementation and tests
3. Push the `main` branch
4. Submit the repository URL and the full SHA from `git rev-parse HEAD`
