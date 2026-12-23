# Day 3 – Agile and Scrum

## Set 1 – Online Grocery Delivery Application

### 1. Product Vision

To provide a convenient grocery delivery application where customers can
browse products, place orders, pay securely and track deliveries from home.

### 2. Scrum Roles

| Role          | Responsibility                                 | Anti-pattern                                   |
| ------------- | ---------------------------------------------- | ---------------------------------------------- |
| Product Owner | Maximizes product value and orders the backlog | Changes priorities without discussing impact   |
| Scrum Master  | Coaches the team and helps remove impediments  | Assigns daily tasks like a manager             |
| Developers    | Plan and deliver a usable increment            | Wait for the Scrum Master to assign every task |

### 3. Epics

| Epic              | Description                                  |
| ----------------- | -------------------------------------------- |
| Browse and Search | Helps customers discover available groceries |
| Cart and Checkout | Helps customers prepare and pay for orders   |
| Delivery Tracking | Helps customers monitor deliveries           |

### 4. INVEST Review

- I – Independent
- N – Negotiable
- V – Valuable
- E – Estimable
- S – Small
- T – Testable

The following review assumes agreed scope and acceptance criteria.

| ID   | Story                   | I   | N   | V   | E   | S   | T   |
| ---- | ----------------------- | --- | --- | --- | --- | --- | --- |
| US01 | Browse categories       | Yes | Yes | Yes | Yes | Yes | Yes |
| US02 | Search groceries        | Yes | Yes | Yes | Yes | Yes | Yes |
| US03 | Filter by price         | Yes | Yes | Yes | Yes | Yes | Yes |
| US04 | View stock availability | Yes | Yes | Yes | Yes | Yes | Yes |
| US05 | Add to cart             | Yes | Yes | Yes | Yes | Yes | Yes |
| US06 | Update quantity         | Yes | Yes | Yes | Yes | Yes | Yes |
| US07 | Remove cart item        | Yes | Yes | Yes | Yes | Yes | Yes |
| US08 | Select delivery address | Yes | Yes | Yes | Yes | Yes | Yes |
| US09 | Pay for order           | Yes | Yes | Yes | Yes | Yes | Yes |
| US10 | View order status       | Yes | Yes | Yes | Yes | Yes | Yes |
| US11 | Receive notifications   | Yes | Yes | Yes | Yes | Yes | Yes |
| US12 | View delivery history   | Yes | Yes | Yes | Yes | Yes | Yes |

Independence here means stories can be developed and tested with agreed
interfaces or sample data. Integration dependencies still need tracking.

### 5. Rewrite Two Weak Stories

**Draft 1**

As a customer, I want to browse, search, filter and purchase groceries
so that I can receive them at home.

Problem: Too large for one story.

Improved stories:

- US01 – Browse grocery categories.
- US02 – Search groceries.
- US03 – Filter groceries by price.
- US05 – Add items to cart.

Checkout and delivery are covered by separate stories.

**Draft 2**

As a customer, I want the application to be better.

Problem: The expected outcome is unclear and difficult to test.

Improved story:

As a customer, I want to view stock availability so that I can choose
available products.

### 6. Acceptance Criteria

#### US01 – Browse Categories

Given the grocery categories exist
When the customer opens the categories page
Then the application displays the available categories.

#### US02 – Search Groceries

Given groceries exist in the catalog
When the customer searches for "milk"
Then matching products are displayed.

Given no products match the search
When the customer submits the search
Then a no-results message is displayed.

#### US04 – View Stock Availability

Given a product has zero available quantity
When the customer opens its details
Then the application displays "Out of stock".

#### US05 – Add Item to Cart

Given a product is in stock
When the customer selects Add to Cart
Then the cart contains the selected product.

Given a product is out of stock
When the customer attempts to add it
Then the system rejects the addition and displays a message.

#### US10 – View Order Status

Given the customer has a confirmed order
When the customer opens order tracking
Then the current delivery status is displayed.

### 7. Prioritisation and Planning Poker

MoSCoW priorities and story points are recorded in backlog.md.

Priority definitions

- Must – Essential for the initial release.
- Should – Important, with a temporary workaround possible.
- Could – Optional if capacity permits.
- Won't – Outside the current release.

#### Reference Story

US05 – Add item to cart – 3 points.

This story requires input validation, stock checking, cart updates
and tests. It serves as a reference for comparing complexity.

#### Example Planning Poker Round

| Story | Initial votes | Final estimate |
| ----- | ------------- | -------------: |
| US05  | 2, 3, 3, 5, 3 |              3 |
| US07  | 1, 1, 2, 1, 1 |              1 |
| US09  | 3, 5, 5, 8, 5 |              5 |

For US09, the higher estimate considered payment failure handling.
The lower estimate assumed an existing payment integration.
After discussing the agreed scope, the example estimate is 5.

These are simulated workshop votes.

Story points measure relative effort, complexity and uncertainty.
They do not directly represent hours.

### 8. Jira Board

The Jira project contains three epics and twelve stories.

- Total estimated points: 33
- JIRA backlog screenshot (3 epics, 12 stories, points): jira-board.png
- Definition of Ready and Done recorded in JIRA (description of GROC-1): jira-dor-dod.png
- Backlog: backlog.md
- Definition of Ready and Done: dor-dod.md

![JIRA backlog](jira-board.png)

![DoR and DoD in JIRA](jira-dor-dod.png)

#### Story ID mapping (document to JIRA)

| Document | JIRA | Story |
| -------- | ---- | ----- |
| US01 | GROC-1 | Browse grocery categories |
| US02 | GROC-2 | Search groceries |
| US03 | GROC-3 | Filter groceries by price |
| US04 | GROC-16 | View stock availability |
| US05 | GROC-9 | Add item to cart |
| US06 | GROC-8 | Update cart quantity |
| US07 | GROC-10 | Remove cart item |
| US08 | GROC-11 | Select delivery address |
| US09 | GROC-12 | Pay for order |
| US10 | GROC-13 | View order status |
| US11 | GROC-14 | Receive delivery notifications |
| US12 | GROC-15 | View delivery history |

JIRA keys differ from the US numbers because JIRA numbers epics and stories together in creation order.
