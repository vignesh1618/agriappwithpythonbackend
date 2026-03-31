from pydantic import BaseModel, EmailStr
from typing import Optional

# 1. REGISTER - Flutter-la irundhu vara data structure
class UserCreate(BaseModel):
    name: str
    email: EmailStr
    phone: str  # <--- Register page-la irundhu vara phone number
    password: str
    role: str = "customer" # Default customer, Flutter-la irundhu dynamic-aa 'farmer' nu varum

# 2. LOGIN - Login auth-ku use aagum
class UserLogin(BaseModel):
    email: EmailStr
    password: str

# 3. RESPONSE - Profile Drawer-la kaatta idhu mukkhiyam
class UserResponse(BaseModel):
    id: int
    name: str
    email: EmailStr
    phone: str # <--- Drawer profile details-ku idhu venum
    role: str

    class Config:
        from_attributes = True

# 4. PRODUCT RESPONSE - Dashboard filtering-ku mukkhiyam
class ProductResponse(BaseModel):
    id: int
    name: str
    price: float
    stock_quantity: float
    category: str # <--- ChoiceChips filter logic-ku idhu mukkhiyam
    unit: str

    class Config:
        from_attributes = True