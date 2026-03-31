from sqlalchemy import Column, Integer, String, Float, ForeignKey, DateTime
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship
from ..database import Base

class Order(Base):
    __tablename__ = "orders"

    id = Column(Integer, primary_key=True, index=True)
    customer_id = Column(Integer, ForeignKey("users.id")) # Order pannuna customer
    product_id = Column(Integer, ForeignKey("products.id")) # Enna product?
    quantity = Column(Float)
    total_price = Column(Float)
    status = Column(String, default="Pending") # Pending, Shipped, Delivered
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    # Relationships
    customer = relationship("User")
    product = relationship("Product")