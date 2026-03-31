from sqlalchemy import Column, Integer, String, Float, ForeignKey
from sqlalchemy.orm import relationship
from ..database import Base

class Product(Base):
    __tablename__ = "products"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True)
    description = Column(String, nullable=True)
    price = Column(Float)
    
    # --- MODULE 2: SMART STOCK ---
    # User summary padi stock tracking-ku ithu help pannum
    stock_quantity = Column(Float, default=0.0) 
    unit = Column(String, default="kg")
    
    # --- MODULE 3: INTELLIGENT MARKETPLACE ---
    # Vegetables, Fruits nu filter panna intha category mukkhiyam
    category = Column(String, default="Vegetables", index=True) 

    farmer_id = Column(Integer, ForeignKey("users.id"))

    # Relationship setup: Farmer (User) kooda connect panrom
    farmer = relationship("User", back_populates="products")