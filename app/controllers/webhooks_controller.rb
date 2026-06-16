class WebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def stripe
    payload = request.body.read
    sig_header = request.env['HTTP_STRIPE_SIGNATURE']
    webhook_secret = ENV['STRIPE_WEBHOOK_SECRET']

    begin
      event = Stripe::Webhook.construct_event(
        payload, sig_header, webhook_secret
      )
    rescue => e
      render json: { error: e.message }, status: 400
      return
    end

    case event['type']
    when 'checkout.session.completed'
      handle_successful_payment(event['data']['object'])
    end

    render json: { received: true }
  end

  private

  def handle_successful_payment(stripe_session)
    customer = Customer.find_by(email: stripe_session['customer_email'])
    return unless customer

    cart = customer.cart
    return unless cart

    # Order banao
    order = Order.create!(
      customer: customer,
      total_amount: stripe_session['amount_total'] / 100.0,
      status: 'paid',
      stripe_payment_intent_id: stripe_session['payment_intent']
    )

    # Order items banao
    cart.cart_items.each do |item|
      OrderItem.create!(
        order: order,
        product: item.product,
        quantity: item.quantity,
        price: item.product.price
      )
    end

    # Invoice banao
    Invoice.create!(
      order: order,
      amount: order.total_amount,
      status: 'paid',
      paid_at: Time.current,
      stripe_invoice_id: stripe_session['id']
    )

    # Cart clear karo
    cart.cart_items.destroy_all
  end

end