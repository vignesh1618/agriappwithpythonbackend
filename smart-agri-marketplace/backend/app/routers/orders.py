from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from .. import models, schemas, oauth2, database
# Direct-aa schemas import pannirukkom circular import thavirkka
from ..schemas.order import OrderResponse, OrderCreate 
from . import orders

router = APIRouter(
    prefix="/orders",
    tags=['Orders']
)

get_db = database.get_db

# 1. CUSTOMER ORDER PLACE PANRA ENDPOINT (Module 4)
@router.post("/", response_model=OrderResponse)
def create_order(
    order: OrderCreate, 
    db: Session = Depends(get_db), 
    current_user_id: int = Depends(oauth2.get_current_user)
):
    # Product irukkaa nu check panrom
    product = db.query(models.product.Product).filter(models.product.Product.id == order.product_id).first()
    if not product:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Product not found")

    # Module 2: Stock check logic
    if product.stock_quantity < order.quantity:
        raise HTTPException(status_code=400, detail="Not enough stock available")

    # Pudhu order create panrom (buyer_id dhaan sariyana name)
    total_price = product.price * order.quantity
    new_order = models.order.Order(
        buyer_id=current_user_id, # customer_id-ku badhila buyer_id
        product_id=order.product_id,
        quantity=order.quantity,
        total_price=total_price,
        status="Pending"
    )
    
    # Module 2: Auto stock update
    product.stock_quantity -= order.quantity
    
    db.add(new_order)
    db.commit()
    db.refresh(new_order)
    return new_order

# 2. CUSTOMER AVANGA ORDERS-AH MATTUM PAARKKA
@router.get("/my-orders", response_model=List[OrderResponse])
def get_my_orders(
    db: Session = Depends(get_db), 
    current_user_id: int = Depends(oauth2.get_current_user)
):
    # buyer_id use panni filter panrom
    orders = db.query(models.order.Order).filter(models.order.Order.buyer_id == current_user_id).all()
    return orders