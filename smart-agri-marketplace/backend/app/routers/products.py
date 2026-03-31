from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from .. import models, database
from ..models.product import Product
from . import auth

# NOTE: main.py-la prefix="/products" irundha, inga prefix thevaiyillai. 
# Adhanaala thaan unga terminal-la 404 error vandhadhu.
router = APIRouter(tags=["Products"])

# 1. ADD PRODUCT (Fixed for Query Parameters)
@router.post("/")
def create_product(
    product_name: str, 
    price: float, 
    category: str, # <--- Flutter ChoiceChips-kku idhu mukkhiyam
    farmer_id: int, 
    db: Session = Depends(database.get_db)
):
    # Farmer ID check
    farmer = db.query(models.user.User).filter(models.user.User.id == farmer_id).first()
    if not farmer:
        raise HTTPException(status_code=404, detail="Farmer not found")

    # DB-la category column makkama sethukkonga
    new_product = Product(
        name=product_name, 
        price=price, 
        category=category, 
        farmer_id=farmer_id,
        stock_quantity=100.0, # Default value
        unit="kg"
    )
    db.add(new_product)
    db.commit()
    db.refresh(new_product)
    return {"message": "Product added successfully", "product": new_product}

# 2. GET ALL PRODUCTS (Fixed path for 404)
@router.get("/")
def get_products(db: Session = Depends(database.get_db)):
    # Ippo baseUrl/products/ nu call panna sariyaa indha function trigger aagum
    products = db.query(Product).all() 
    return products

# 3. DELETE PRODUCT
@router.delete("/{product_id}")
def delete_product(product_id: int, db: Session = Depends(database.get_db)):
    product_query = db.query(Product).filter(Product.id == product_id)
    product = product_query.first()

    if product == None:
        raise HTTPException(status_code=404, detail=f"Product with id {product_id} not found")

    product_query.delete(synchronize_session=False)
    db.commit()
    return {"message": "Product deleted successfully"}