import AppKit
import Foundation
import SwiftUI
import CartDomain
import CatalogData
import ShoppingApp

// A small visual shell for exercising the package's domain logic.
@main struct ShopDemo: App {
    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        DispatchQueue.main.async { NSApplication.shared.activate(ignoringOtherApps: true) }
    }

    var body: some Scene {
        WindowGroup { ShopView().frame(minWidth: 760, minHeight: 560) }
    }
}

private struct ShopView: View {
    @State private var shop = Shop(source: LocalCatalog(data: Data("""
    [{"id":"apple","name":"Apple","priceCents":125},
     {"id":"tea","name":"Tea","priceCents":340}]
    """.utf8)))
    @State private var revision = 0

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.95, green: 0.97, blue: 1.0), .white], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    HStack(alignment: .top, spacing: 20) { catalogCard; cartCard }
                }
                .padding(32)
                .frame(maxWidth: 920, alignment: .leading)
            }
        }
        .id(revision)
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Label("Market", systemImage: "bag.fill")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.indigo)
                Text("Pick something lovely for today.").font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Button(action: reloadCatalog) { Label("Reload catalog", systemImage: "arrow.clockwise") }
                .buttonStyle(.borderedProminent).tint(.indigo).controlSize(.large)
        }
    }

    private var catalogCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Catalog", systemImage: "square.grid.2x2.fill").font(.title3.weight(.semibold))
            switch shop.catalogState {
            case .idle: emptyState(icon: "arrow.down.circle", title: "Your catalog is ready", message: "Reload it to see today’s products.")
            case .loading: ProgressView("Loading products…").frame(maxWidth: .infinity, minHeight: 180)
            case .failed: emptyState(icon: "exclamationmark.triangle", title: "Couldn’t load the catalog", message: "Try reloading once more.")
            case .loaded(let products) where products.isEmpty: emptyState(icon: "tray", title: "Nothing here yet", message: "The catalog is currently empty.")
            case .loaded(let products): VStack(spacing: 10) { ForEach(products, id: \.id) { productRow($0) } }
            }
        }
        .padding(22).frame(maxWidth: .infinity, alignment: .leading).cardStyle()
    }

    private var cartCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Your cart", systemImage: "cart.fill").font(.title3.weight(.semibold))
                Spacer()
                Text("\(shop.cart.lines.reduce(0) { $0 + $1.quantity }) items").font(.caption.weight(.medium)).foregroundStyle(.secondary)
            }
            if shop.cart.lines.isEmpty {
                emptyState(icon: "cart", title: "Your cart is empty", message: "Add an item from the catalog.")
            } else {
                VStack(spacing: 12) { ForEach(shop.cart.lines, id: \.product.id) { cartRow($0) } }
            }
            Divider()
            HStack {
                Text("Subtotal").foregroundStyle(.secondary)
                Spacer()
                Text(cents((try? shop.cart.subtotalCents()) ?? 0)).font(.title3.weight(.bold))
            }
        }
        .padding(22).frame(width: 290, alignment: .leading).cardStyle()
    }

    private func productRow(_ product: Product) -> some View {
        HStack(spacing: 12) {
            Group {
                if product.id == "apple" {
                    Text("🍎").font(.system(size: 24))
                } else {
                    Image(systemName: "cup.and.saucer.fill").font(.title3).foregroundStyle(Color.orange)
                }
            }
            .frame(width: 42, height: 42)
            .background(Color.white.opacity(0.75), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(product.name).font(.headline)
                Text(cents(product.priceCents)).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Button("Add") { try? shop.add(id: product.id); revision += 1 }
                .buttonStyle(.plain)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .background(Color.blue, in: Capsule())
        }
        .padding(12).background(Color.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func cartRow(_ line: CartLine) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(line.product.name).font(.subheadline.weight(.semibold))
                Text("\(line.quantity) × \(cents(line.product.priceCents))").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button { try? shop.remove(id: line.product.id); revision += 1 } label: { Image(systemName: "minus") }
                .buttonStyle(.bordered).accessibilityLabel("Remove one \(line.product.name)")
        }
        .padding(.vertical, 4)
    }

    private func emptyState(icon: String, title: String, message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 30, weight: .medium)).foregroundStyle(Color.indigo.opacity(0.75))
            Text(title).font(.headline)
            Text(message).font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 150)
    }

    private func reloadCatalog() { shop.reload(); revision += 1 }
    private func cents(_ value: Int) -> String { String(format: "$%.2f", Double(value) / 100) }
}

private extension View {
    func cardStyle() -> some View {
        padding(1)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 24, style: .continuous).stroke(Color.white.opacity(0.8), lineWidth: 1) }
            .shadow(color: Color.indigo.opacity(0.10), radius: 18, y: 8)
    }
}
