# shopify_script_simulation.rb

# --- Simulate Product Data ---
PRODUCTS = {
  "SKU001" => { name: "Product A", price: 100.00 },
  "SKU002" => { name: "Product B", price: 50.00 },
  "SKU003" => { name: "Product C", price: 20.00 }
}

# --- Simulate a Shopping Cart ---
# Each item in the cart will be a hash: { sku: "SKU...", quantity: N }
cart_items_scenario_1 = [
  { sku: "SKU001", quantity: 1 },
  { sku: "SKU002", quantity: 1 }
]

cart_items_scenario_2 = [
  { sku: "SKU001", quantity: 2 },
  { sku: "SKU003", quantity: 1 }
]

# --- Simulate Shopify Script Logic (Ruby-based) ---
# This function represents what a Shopify Script would do to apply a discount.
def apply_bundle_discount_script(cart_items)
  # This script applies a 10% discount if both Product A (SKU001) and Product B (SKU002) are in the cart.
  has_product_a = cart_items.any? { |item| item[:sku] == "SKU001" }
  has_product_b = cart_items.any? { |item| item[:sku] == "SKU002" }

  if has_product_a && has_product_b
    puts "  [Shopify Script] Bundle discount applied: 10% off total!" # Illustrates active script behavior
    return 0.10 # 10% discount
  end

  0.0 # No discount
end

# --- Checkout Calculation Function ---
def calculate_total(cart_items, use_script: true)
  subtotal = 0.0
  cart_items.each do |item|
    product = PRODUCTS[item[:sku]]
    if product
      subtotal += product[:price] * item[:quantity]
    else
      puts "Warning: Product with SKU #{item[:sku]} not found."
    end
  end

  discount_percentage = 0.0
  if use_script
    # This is where the Shopify Script would be invoked in a live environment.
    discount_percentage = apply_bundle_discount_script(cart_items)
  else
    puts "  [Shopify Script Disabled] No custom discounts applied." # Illustrates post-deprecation behavior
  end

  discount_amount = subtotal * discount_percentage
  final_total = subtotal - discount_amount

  {
    subtotal: subtotal,
    discount_amount: discount_amount,
    final_total: final_total
  }
end

# --- Demonstration ---
puts "--- Scenario 1: Cart with Product A and Product B (eligible for discount) ---"
puts "Cart items: #{cart_items_scenario_1.map { |item| "#{item[:quantity]}x #{PRODUCTS[item[:sku]][:name]}" }.join(', ')}"

# Before June 30, 2024 (Scripts active)
puts "\nCheckout with Shopify Script (Before June 30, 2024):"
result_active = calculate_total(cart_items_scenario_1, use_script: true)
puts "  Subtotal: $#{'%.2f' % result_active[:subtotal]}"
puts "  Discount: $#{'%.2f' % result_active[:discount_amount]}"
puts "  Final Total: $#{'%.2f' % result_active[:final_total]}"

# After June 30, 2024 (Scripts deprecated)
puts "\nCheckout WITHOUT Shopify Script (After June 30, 2024):"
result_deprecated = calculate_total(cart_items_scenario_1, use_script: false)
puts "  Subtotal: $#{'%.2f' % result_deprecated[:subtotal]}"
puts "  Discount: $#{'%.2f' % result_deprecated[:discount_amount]} (None, as script is disabled)"
puts "  Final Total: $#{'%.2f' % result_deprecated[:final_total]}"
puts "  Difference: $#{'%.2f' % (result_deprecated[:final_total] - result_active[:final_total])} (Potential revenue loss/customer dissatisfaction)"


puts "\n"
puts "--- Scenario 2: Cart with Product A (x2) and Product C (not eligible for discount) ---"
puts "Cart items: #{cart_items_scenario_2.map { |item| "#{item[:quantity]}x #{PRODUCTS[item[:sku]][:name]}" }.join(', ')}"

# Before June 30, 2024 (Scripts active) - No discount expected here
puts "\nCheckout with Shopify Script (Before June 30, 2024):"
result_active_2 = calculate_total(cart_items_scenario_2, use_script: true)
puts "  Subtotal: $#{'%.2f' % result_active_2[:subtotal]}"
puts "  Discount: $#{'%.2f' % result_active_2[:discount_amount]}"
puts "  Final Total: $#{'%.2f' % result_active_2[:final_total]}"

# After June 30, 2024 (Scripts deprecated) - Still no discount, as conditions weren't met
puts "\nCheckout WITHOUT Shopify Script (After June 30, 2024):"
result_deprecated_2 = calculate_total(cart_items_scenario_2, use_script: false)
puts "  Subtotal: $#{'%.2f' % result_deprecated_2[:subtotal]}"
puts "  Discount: $#{'%.2f' % result_deprecated_2[:discount_amount]} (Still none)"
puts "  Final Total: $#{'%.2f' % result_deprecated_2[:final_total]}"
puts "  Difference: $#{'%.2f' % (result_deprecated_2[:final_total] - result_active_2[:final_total])}"
