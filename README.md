[![Swift 6.0+](https://img.shields.io/badge/Swift-6.0+-green.svg)](https://swift.org) [![iOS18.5+](https://img.shields.io/badge/iOS-18.5+-green)](https://developer.apple.com)

# Description

Gran Sol is a TDD-first iOS demo app for a restaurant ordering system. It demonstrates SwiftUI + Swift Concurrency + Vapor full-stack development, with test-driven design as the primary discipline.

The app fetches remote menu data, lets customers browse the menu, select dishes, and submit and pay their orders.It tracks conversion metrics between adding items and completing orders via analytics.

All core business logic lives in view models and service abstractions. Production code is kept thin; behavior is verified with unit tests.

Test targets contain reusable **Fixtures, TestDoubles, and Utilities** for test isolation, including Stub, Spy, Fake, Dummy implementations for network, payment and analytics dependencies.

Every test file maps to its corresponding production module, validating behavior rather than implementation details.

# How to Use the Project

The project has been tested on iPhone.

You need to run the VprServer in the background at all times while working throught the project, to fetch JSON data, download images and more.

- **Step 1**: Open the VaporServer folder manually, then double-click Package.swift.

Xcode will launch the project and automatically download all Swift Package Manager dependencies.

- **Step 2**: Select the target My Mac, then click the Run button to build and launch the server.

The Xcode console will appear at the bottom of the window, showing the following log when startup succeeds:

```plainText
[ INFO ] Server starting on http://127.0.0.1:8080

For further reference, see the official Vapor documentation: https://docs.vapor.codes/getting-started/hello-world/
```

# Source Code

To better navigate the project, here is a list of all the source code files, together with a quick description.

## Production Code Structure

- **DataModels**: Core domain models for menu and order, alongside banner definitions and API DTOs (request and response).

- **ViewModels**: ViewModels encapsulate presentation logic for the feature. They also often paired with their correcsponding views, and may also be shared among related subviews to keep state consistent. Views reamin lightweight and focused on layout.

- **Views**: Pure UI presentation layer, only responsible for layout and display, without any business logic.

- **PaymentProcessing**: Third-party payment service abstraction layer, decoupling order payment logic from concrete payment SDK implementations.

- **EventLogging**: Third-party analytics abstraction layer, tracking the ratio between the times patrons look at an item’s details and the times they order it.

- **Network**: Networking layer based on protocol abstraction. Defines request endpoints, network client interfaces and menu data fetching services, supporting real network implementation and placeholder implementation.

- **Storage**: Leverages `UserDefaults` for lightweight local persistence. Preserves user order data across app launches and system background termination.

- **Utilities**: General helper tools, including menu data grouping, network request encapsulation, sample mock data and system extension methods.

## Test Code Structure (TDD Support)

- **Fixtures**: Provides standardized fixed test fixtures for domain entities, supplying consistent test data across unit tests.

- **TestDoubles**: Contains stub, spy and dummy implementations for all protocols and ViewModels.

- **Utilities**: Test dedicated helper tools, including custom test assertions and task simulation tools, unifying test writing specifications and improving test reusability.

- **Unit Test Suites**:

### `MenuGroupingTests.swift`

It is used to translate the following testing behavior: given an array of dishes, returns an array of sections, where each section holds all the items of a single category. The `MenuItem`, `MenuSection`, `MenuCategory` types and the `groupMenuByCategory` method are implemented at this stage.

### `MenuRowViewModelTests.swift`

It is concerned with add the word to indicate which items are spicy, and implements `MenuRow.ViewModel`.

### `MenuListViewModelTests.swift`

The main aim is to test the way a view updates when it receives new data. By making the `MenuList.ViewModel` expose a `@Published` property `sections`, which uses `RemoteData` to represent all the possible states (not asked, loading, loaded, failed to load), and testing that using asynchronous expectations. And decouple ViewModel from the concrete data source (`sampleData`) using the Dependency Inversion Principle (DIP), by definting a protocol `MenuFetching`, and having `MenuList.ViewModel` use it as the type it expects for its menu fetching component.

### `BannerCarouselListViewModelTests.swift`

Verifies banner loading, carousel state transitions, and destination resolution logic for banner navigation.

### `MenuScreenViewModelTests.swift`

Validates the view model composes its child view models correctly, and tests `resolveDestination` to map `BannerDestination` to the matching `MenuItem` or return nil when unavailable.

### `MenuItemJSONTests.swift`

It's about how to use tests to drive writing logic to decode JSON data into a model object.

### `APIClientTests.swift`

Validates the API client implementation across multiple fetching protocols: `MenuFetching`, `MenuItemFetching`, `StockReserving`, `BannerFetching`, `ImageFetching`. It uses the DIP and Stub Test Double to decouple the code from the network's real-world constraints. `NetworkFetching` abstracts the underlying `URLSession` behavior, while `NetworkFetchingStub`simulates network outputs to drive the system under test.

### `OrderControllerTests.swift`

It tests `OrderController`'s function, which holds the order model, adds or removes its item to or from the order, resets the order.

### `MenuItemDetailViewModelTests.swift`

The test is for how `MenuItemDetail.ViewModel` should manage the button to update the order through `OrderController`.

### `OrderButtonViewModelTests.swift`

The test is for once the order changes state, `OrderButton` should show the total price or not.

### `OrderItemSheetViewModelTests.swift`

It validates `OrderItemSheet.ViewModel` state: it verifies the view model correctly loads the added order items and produces the formatted item-count display text.

### `OrderItemDetailViewModelTests.swift`

Verifies quantity adjustment actions and presentation outputs for a menu item, including item information display, quantity controls and price.

### `OrderFlyPaymentsTests.swift`

Because we can't write a test for a third-party SDK `FlyPaymentsProcessor` directly, so we build it's `payload` to `hippoPaymentsPayload`'s `flyPaymentsPayload`, and this test is for the payload logic implementation.

### `CheckoutItemRowViewModelTests.swift`

Validates that the row's displayed name, price and quantity values correctly derive from its underlying order item.

### `CheckoutItemsListViewModelTests.swift`

Tests the collapsible grouping behaviour for checkout items: partitioning items into visible and collapsible groups, expand-button visibility, count display, button label and expand-toggle state changes.

### `PaymentCheckoutViewModelTests.swift`

The test is for once the order changes state, `PaymentCheckout` should show the list of dishes and the total price summay; submit the order and pay for it using Fly Payments, a third-party service; notify the customer the payment outcome using the alert, and retry when the payment failure.
