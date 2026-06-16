class CheckoutsController < ApplicationController
  before_action :authenticate_customer!
  before_action :transfer_guest_cart

  def new
    @cart = current_customer.cart
    @cart_items = @cart ? @cart.cart_items.includes(:product) : []
    @total = @cart_items.sum { |item| item.product.price * item.quantity }
  end

  def create
    @cart = current_customer.cart
    @cart_items = @cart.cart_items.includes(:product)

    # Cart empty check
    if @cart_items.empty?
      redirect_to cart_path, alert: 'Cart is empty!'
      return
    end

    # Stripe ke liye items banao
    line_items = @cart_items.map do |item|
      {
        price_data: {
          currency: 'usd',
          product_data: { name: item.product.name },
          unit_amount: (item.product.price * 100).to_i
        },
        quantity: item.quantity
      }
    end

    # Stripe session banao
    session = Stripe::Checkout::Session.create({
      payment_method_types: ['card'],
      line_items: line_items,
      mode: 'payment',
      success_url: orders_url + '?session_id={CHECKOUT_SESSION_ID}',
      cancel_url: cart_url,
      customer_email: current_customer.email
    })

    redirect_to session.url, allow_other_host: true
  end

  private

  def transfer_guest_cart
    return if session[:cart].blank?
    return unless customer_signed_in?

    cart = current_customer.cart || current_customer.create_cart

    session[:cart].each do |product_id, quantity|
      product = Product.find_by(id: product_id)
      next unless product
      item = cart.cart_items.find_or_initialize_by(product: product)
      item.quantity = (item.quantity || 0) + quantity
      item.save
    end

    session.delete(:cart)
  end

end