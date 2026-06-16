class CartItemsController < ApplicationController

  def create
    product = Product.find(params[:product_id])

    if customer_signed_in?
      # Login hai → Database mein save karo
      cart = current_customer.cart || current_customer.create_cart
      item = cart.cart_items.find_or_initialize_by(product: product)
      item.quantity = (item.quantity || 0) + 1
      item.save
    else
      # Guest → Session mein save karo
      session[:cart] ||= {}
      session[:cart][product.id.to_s] = (session[:cart][product.id.to_s] || 0) + 1
    end

    redirect_back fallback_location: products_path, notice: 'Item added to cart!'
  end

  def destroy
    if customer_signed_in?
      CartItem.find(params[:id]).destroy
    else
      session[:cart].delete(params[:id].to_s)
    end
    redirect_to cart_path
  end

end