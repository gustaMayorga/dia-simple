from pydantic import BaseModel
from typing import Optional, List
from datetime import date

# Base Schemas
class RoleBase(BaseModel):
    name: str
    description: Optional[str] = None

class UserBase(BaseModel):
    email: str
    is_active: Optional[bool] = True
    role_id: Optional[int] = None

class AppointmentBase(BaseModel):
    title: str
    date: str
    description: str | None = None
    client_id: Optional[int] = None

class ClientBase(BaseModel):
    name: str
    email: str
    phone: str
    notes: Optional[str] = None
    last_contact_date: Optional[date] = None
    total_revenue: Optional[float] = None
    pipeline_id: Optional[int] = None
    stage_id: Optional[int] = None

class TaskBase(BaseModel):
    title: str
    description: str
    due_date: str
    is_completed: Optional[bool] = False
    client_id: Optional[int] = None

# Create Schemas
class RoleCreate(RoleBase):
    pass

class UserCreate(UserBase):
    password: str

class AppointmentCreate(AppointmentBase):
    pass

class ClientCreate(ClientBase):
    pass

class TaskCreate(TaskBase):
    pass

class CategoryBase(BaseModel):
    name: str

class CategoryCreate(CategoryBase):
    pass

class Category(CategoryBase):
    id: int

    class Config:
        from_attributes = True

class IncomeBase(BaseModel):
    amount: float
    description: Optional[str] = None
    date: str
    due_date: str
    status: str
    category_id: Optional[int] = None
    client_id: Optional[int] = None

class IncomeCreate(IncomeBase):
    pass

class Income(IncomeBase):
    id: int
    user_id: int
    category: Optional[Category] = None
    client: Optional["Client"] = None

    class Config:
        from_attributes = True

class ExpenseBase(BaseModel):
    amount: float
    description: Optional[str] = None
    date: str
    due_date: str
    status: str
    category_id: Optional[int] = None
    client_id: Optional[int] = None

class ExpenseCreate(ExpenseBase):
    pass

class Expense(ExpenseBase):
    id: int
    user_id: int
    category: Optional[Category] = None
    client: Optional["Client"] = None

    class Config:
        from_attributes = True

class AlertBase(BaseModel):
    title: str
    description: Optional[str] = None
    due_date: date
    is_read: Optional[bool] = False
    client_id: Optional[int] = None
    event_type: str
    event_id: int

class AlertCreate(AlertBase):
    pass

class Alert(AlertBase):
    id: int
    user_id: int

    class Config:
        from_attributes = True

class QuotationBase(BaseModel):
    title: str
    description: Optional[str] = None
    date: date
    amount: float
    status: Optional[str] = "pending"
    client_id: Optional[int] = None

class QuotationCreate(QuotationBase):
    pass

class Quotation(QuotationBase):
    id: int
    user_id: int

    class Config:
        from_attributes = True

class AlertConfigurationBase(BaseModel):
    event_type: str
    days_before_due: Optional[int] = 1
    status_filter: Optional[str] = None
    is_active: Optional[bool] = True

class AlertConfigurationCreate(AlertConfigurationBase):
    pass

class AlertConfiguration(AlertConfigurationBase):
    id: int
    user_id: int

    class Config:
        from_attributes = True

class PipelineBase(BaseModel):
    name: str

class PipelineCreate(PipelineBase):
    pass

class StageBase(BaseModel):
    name: str
    order: int

class StageCreate(StageBase):
    pass

# Full Schemas (including data from database)
class Role(RoleBase):
    id: int
    users: List["User"] = []

    class Config:
        from_attributes = True

class User(UserBase):
    id: int
    appointments: List["Appointment"] = []
    alerts: List["Alert"] = [] # Add alerts to User schema
    quotations: List["Quotation"] = [] # Add quotations to User schema

    class Config:
        from_attributes = True

class Appointment(AppointmentBase):
    id: int
    owner_id: int
    client: Optional["Client"] = None

    class Config:
        from_attributes = True

class Stage(StageBase):
    id: int
    pipeline_id: int
    clients: List["Client"] = []

    class Config:
        from_attributes = True

class Pipeline(PipelineBase):
    id: int
    user_id: int
    stages: List[Stage] = []
    clients: List["Client"] = []

    class Config:
        from_attributes = True

class Client(ClientBase):
    id: int
    appointments: List["Appointment"] = []
    tasks: List["Task"] = []
    incomes: List["Income"] = []
    expenses: List["Expense"] = []
    alerts: List["Alert"] = [] # Add alerts to Client schema
    quotations: List["Quotation"] = [] # Add quotations to Client schema
    pipeline: Optional[Pipeline] = None
    stage: Optional[Stage] = None

    class Config:
        from_attributes = True

class Task(TaskBase):
    id: int
    client: Optional["Client"] = None

    class Config:
        from_attributes = True

# Token Schemas
class Token(BaseModel):
    access_token: str
    token_type: str
    user_id: int

class TokenData(BaseModel):
    email: Optional[str] = None


class ClientHistoryEvent(BaseModel):
    event_type: str
    event_id: int
    title: str
    date: str
    description: Optional[str] = None

    class Config:
        from_attributes = True

class ClientHistory(BaseModel):
    events: List[ClientHistoryEvent]

# Rebuild models to resolve forward references
Role.model_rebuild()
User.model_rebuild()
Appointment.model_rebuild()
Client.model_rebuild()
Task.model_rebuild()
Alert.model_rebuild()
Quotation.model_rebuild()
Pipeline.model_rebuild()
Stage.model_rebuild()
