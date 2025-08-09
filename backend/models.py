from sqlalchemy import Boolean, Column, ForeignKey, Integer, String, Float, Date
from sqlalchemy.orm import relationship

from database import Base

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    email = Column(String, unique=True, index=True)
    hashed_password = Column(String)
    is_active = Column(Boolean, default=True)
    role_id = Column(Integer, ForeignKey("roles.id"))

    role = relationship("Role", back_populates="users")
    appointments = relationship("Appointment", back_populates="owner")

class Role(Base):
    __tablename__ = "roles"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, unique=True, index=True)

    users = relationship("User", back_populates="role")

class Appointment(Base):
    __tablename__ = "appointments"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    date = Column(String, index=True)
    description = Column(String, index=True)
    owner_id = Column(Integer, ForeignKey("users.id"))
    client_id = Column(Integer, ForeignKey("clients.id"), nullable=True)

    owner = relationship("User", back_populates="appointments")
    client = relationship("Client")

class Client(Base):
    __tablename__ = "clients"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True)
    email = Column(String, unique=True, index=True)
    phone = Column(String, index=True)
    notes = Column(String, nullable=True) # Nuevo campo para notas
    last_contact_date = Column(Date, nullable=True) # Nuevo campo para la última fecha de contacto
    total_revenue = Column(Float, default=0.0) # Nuevo campo para el total de ingresos
    pipeline_id = Column(Integer, ForeignKey("pipelines.id"), nullable=True)
    stage_id = Column(Integer, ForeignKey("stages.id"), nullable=True)

    appointments = relationship("Appointment", back_populates="client")
    tasks = relationship("Task", back_populates="client")
    incomes = relationship("Income", back_populates="client")
    expenses = relationship("Expense", back_populates="client")
    pipeline = relationship("Pipeline", back_populates="clients")
    stage = relationship("Stage", back_populates="clients")

class Task(Base):
    __tablename__ = "tasks"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    description = Column(String, index=True)
    due_date = Column(String, index=True)
    is_completed = Column(Boolean, default=False)
    client_id = Column(Integer, ForeignKey("clients.id"), nullable=True)

    client = relationship("Client")

class Income(Base):
    __tablename__ = "incomes"

    id = Column(Integer, primary_key=True, index=True)
    amount = Column(Integer, index=True)
    description = Column(String, index=True)
    date = Column(String, index=True)
    due_date = Column(String, index=True, nullable=True)
    status = Column(String, index=True, default="pending") # e.g., "pending", "paid", "received"
    user_id = Column(Integer, ForeignKey("users.id"))
    category_id = Column(Integer, ForeignKey("categories.id"), nullable=True)
    client_id = Column(Integer, ForeignKey("clients.id"), nullable=True)

    user = relationship("User", backref="incomes")
    category = relationship("Category", back_populates="incomes")
    client = relationship("Client")

class Expense(Base):
    __tablename__ = "expenses"

    id = Column(Integer, primary_key=True, index=True)
    amount = Column(Integer, index=True)
    description = Column(String, index=True)
    date = Column(String, index=True)
    due_date = Column(String, index=True, nullable=True)
    status = Column(String, index=True, default="pending") # e.g., "pending", "paid", "received"
    user_id = Column(Integer, ForeignKey("users.id"))
    category_id = Column(Integer, ForeignKey("categories.id"), nullable=True)
    client_id = Column(Integer, ForeignKey("clients.id"), nullable=True)

    user = relationship("User", backref="expenses")
    category = relationship("Category", back_populates="expenses")
    client = relationship("Client")

class Category(Base):
    __tablename__ = "categories"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, unique=True, index=True)

    incomes = relationship("Income", back_populates="category")
    expenses = relationship("Expense", back_populates="category")

class Alert(Base):
    __tablename__ = "alerts"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    description = Column(String, nullable=True)
    due_date = Column(Date, index=True)
    is_read = Column(Boolean, default=False)
    user_id = Column(Integer, ForeignKey("users.id"))
    client_id = Column(Integer, ForeignKey("clients.id"), nullable=True)
    event_type = Column(String, index=True)
    event_id = Column(Integer, index=True)

    user = relationship("User", backref="alerts")
    client = relationship("Client", backref="alerts")

class Quotation(Base):
    __tablename__ = "quotations"

    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, index=True)
    description = Column(String, nullable=True)
    date = Column(Date, index=True)
    amount = Column(Float, index=True)
    status = Column(String, index=True, default="pending") # e.g., "pending", "accepted", "rejected"
    user_id = Column(Integer, ForeignKey("users.id"))
    client_id = Column(Integer, ForeignKey("clients.id"), nullable=True)

    user = relationship("User", backref="quotations")
    client = relationship("Client", backref="quotations")

class AlertConfiguration(Base):
    __tablename__ = "alert_configurations"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    event_type = Column(String, index=True) # 'task', 'income', 'expense'
    days_before_due = Column(Integer, default=1)
    status_filter = Column(String, nullable=True) # 'pending', 'false' for tasks
    is_active = Column(Boolean, default=True)

    user = relationship("User", backref="alert_configurations")

class Pipeline(Base):
    __tablename__ = "pipelines"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))

    user = relationship("User", backref="pipelines")
    stages = relationship("Stage", back_populates="pipeline", order_by="Stage.order")
    clients = relationship("Client", back_populates="pipeline")

class Stage(Base):
    __tablename__ = "stages"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, index=True)
    order = Column(Integer, index=True) # Order of stages within a pipeline
    pipeline_id = Column(Integer, ForeignKey("pipelines.id"))

    pipeline = relationship("Pipeline", back_populates="stages")
    clients = relationship("Client", back_populates="stage")
