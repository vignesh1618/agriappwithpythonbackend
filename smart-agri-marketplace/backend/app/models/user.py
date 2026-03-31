from sqlalchemy import Column, Integer, String
from ..database import Base
from sqlalchemy.orm import relationship

class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String)
    email = Column(String, unique=True, index=True)
    # Register-kku mukkhiyamaana phone column
    phone = Column(String, unique=True, index=True) 
    password = Column(String)
    role = Column(String)

    # Relationship between User and Product
    products = relationship("Product", back_populates="farmer")