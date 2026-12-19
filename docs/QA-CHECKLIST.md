# Fizoo — Manual QA Checklist

Run on Muhammad's phone after installing the APK (final judge).

## Customer flow
- [ ] Splash shows maroon/gold Fizoo, then Home opens
- [ ] Home rail: swipe left/right, center product large, sides faded, price tag visible
- [ ] Marquee offer strip scrolls under the rail
- [ ] Men / Women cards open filtered shop
- [ ] Each category section (Hoodies, T-Shirts, Jackets, Pants, Kurti, Shirts, Dresses) scrolls sideways, VIEW ALL opens full grid
- [ ] Shop: search by name works; category chips filter; sort by price works
- [ ] Product detail: swipe photos, tap color dots, select size (Add to bag turns maroon/gold), sale price + discount chip shown, stock shown
- [ ] Add to bag without size shows "Please select a size first"
- [ ] Out-of-stock product (Denim Trucker Jacket) cannot be added
- [ ] Wishlist heart adds/removes; Wishlist screen shows saved items
- [ ] Bag: quantity +/- works, remove works, totals update
- [ ] Coupon FIZOO10 gives 10% off; wrong code shows error
- [ ] Delivery Rs. 250 below Rs. 5,000, FREE at/above Rs. 5,000
- [ ] Checkout sheet slides up; guest is asked to login
- [ ] Sign up new account, logout, login again; wrong password shows error
- [ ] Forgot password with unknown email shows error
- [ ] Place COD order: confirmation with order number FZ-xxxx
- [ ] Place JazzCash order without reference/screenshot is blocked; with reference it places
- [ ] Upload payment screenshot in checkout, preview shows
- [ ] My Orders shows order; detail shows status steps Pending → Confirmed → Shipped → Delivered
- [ ] Write a review with stars; review appears on product
- [ ] Notifications screen shows order placed + status change messages
- [ ] Saved addresses add/remove; checkout prefills name/phone/address
- [ ] Newsletter signup with valid email shows welcome message
- [ ] WhatsApp button opens WhatsApp chat
- [ ] Dark mode toggle switches whole app
- [ ] Return policy and About/Contact screens open with correct info
- [ ] Close and reopen app: cart, wishlist, orders, login still saved

## Admin flow (login admin@fizoo.pk)
- [ ] Admin Panel card visible in Profile only for admin
- [ ] Dashboard: today's orders, pending, total sale, products, customers
- [ ] Add product with photo upload; it appears in shop/home
- [ ] Edit product price/stock; delete product (with confirmation)
- [ ] Add/delete category
- [ ] Orders: change status through all steps; customer sees new status + notification
- [ ] Verify JazzCash/Bank payment; screenshot visible in admin order
- [ ] Cancel an order; customer sees cancelled state
- [ ] Add coupon, toggle inactive (stops working in cart), delete coupon
- [ ] Settings: change delivery charges + free threshold; cart reflects new values
- [ ] Settings: set real JazzCash number, bank details, WhatsApp number; checkout/WhatsApp use them
- [ ] Users: make another user admin; that user sees Admin Panel; remove admin
- [ ] Reviews: delete an inappropriate review

## Edge cases
- [ ] Empty cart checkout not possible
- [ ] Slow/no internet: cached images show, placeholders instead of crash
- [ ] Very long product name does not break card layout
- [ ] App rotates / small screen: no overflow errors
