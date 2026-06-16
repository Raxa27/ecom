class CartsController < ApplicationController

  def show
    if customer_signed_in?
      # Database se cart lo
      @cart = current_customer.cart
      @cart_items = @cart ? @cart.cart_items.includes(:product) : []
      @total = @cart_items.sum { |item| item.product.price * item.quantity }
    else
      # Session se cart lo
      @cart_items = session_cart_items
      @total = @cart_items.sum { |item| item[:product].price * item[:quantity] }
    end
  end

  private

  def session_cart_items
    return [] if session[:cart].blank?
    session[:cart].map do |product_id, quantity|
      product = Product.find_by(id: product_id)
      { product: product, quantity: quantity } if product
    end.compact
  end

end