import XCTest
import CartDomain
import CatalogData
import ShoppingApp

final class CartAndCatalogTests: XCTestCase {
    private let apple = Product(id: "apple", name: "Apple", priceCents: 125)
    private let tea = Product(id: "tea", name: "Tea", priceCents: 340)

    func testRemovalAndReadditionPreserveRequiredOrder() throws {
        var cart = Cart()
        try cart.add(apple)
        try cart.add(tea)
        try cart.remove(id: apple.id)
        try cart.add(apple)

        XCTAssertEqual(cart.lines, [
            CartLine(product: tea, quantity: 1),
            CartLine(product: apple, quantity: 1)
        ])
    }

    func testInvalidAddAndUnknownRemovalLeaveCartUnchanged() throws {
        var cart = Cart()
        try cart.add(apple)
        let original = cart.lines

        XCTAssertThrowsError(try cart.add(Product(id: "apple", name: "Different", priceCents: 125))) {
            XCTAssertEqual($0 as? CartError, .invalidProduct)
        }
        XCTAssertThrowsError(try cart.remove(id: "missing")) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
        XCTAssertEqual(cart.lines, original)
    }

    func testCatalogDecodingAndRemoteFetchCount() throws {
        let data = Data("[{\"id\":\"apple\",\"name\":\"Apple\",\"priceCents\":125}]".utf8)
        XCTAssertEqual(try LocalCatalog(data: data).load(), [apple])

        var fetchCount = 0
        let remote = RemoteCatalog(fetch: {
            fetchCount += 1
            return data
        })
        XCTAssertEqual(try remote.load(), [apple])
        XCTAssertEqual(fetchCount, 1)
        XCTAssertThrowsError(try LocalCatalog(data: Data("{}".utf8)).load())
    }

    func testShopFailureAndCartSurvivesReload() throws {
        final class Source: CatalogSource {
            let products: [Product]
            var shouldFail = false
            init(products: [Product]) {
                self.products = products
            }
            func load() throws -> [Product] {
                if shouldFail { throw TestError.failed }
                return products
            }
        }
        enum TestError: Error { case failed }

        let source = Source(products: [apple])
        let shop = Shop(source: source)
        shop.reload()
        try shop.add(id: apple.id)
        source.shouldFail = true
        shop.reload()

        XCTAssertEqual(shop.catalogState, .failed)
        XCTAssertEqual(shop.cart.lines, [CartLine(product: apple, quantity: 1)])
        XCTAssertThrowsError(try shop.add(id: apple.id)) {
            XCTAssertEqual($0 as? CartError, .unknownProduct)
        }
    }

    func testCheckoutValidatesDiscount() throws {
        struct FixedDiscount: DiscountStrategy {
            let amount: Int
            func discountCents(for subtotalCents: Int) -> Int { amount }
        }

        var cart = Cart()
        try cart.add(apple)
        XCTAssertEqual(try checkoutTotal(cart: cart, strategy: FixedDiscount(amount: 25)), 100)
        XCTAssertThrowsError(try checkoutTotal(cart: cart, strategy: FixedDiscount(amount: -1))) {
            XCTAssertEqual($0 as? CheckoutError, .invalidDiscount)
        }
    }
}
