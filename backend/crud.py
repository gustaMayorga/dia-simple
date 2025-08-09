from sqlalchemy.orm import Session
from typing import Optional, List
from datetime import date, timedelta

import models, schemas
from auth import get_password_hash


def get_user(db: Session, user_id: int):
    return db.query(models.User).filter(models.User.id == user_id).first()


def get_user_by_email(db: Session, email: str):
    return db.query(models.User).filter(models.User.email == email).first()


def get_users(db: Session, skip: int = 0, limit: int = 100):
    return db.query(models.User).offset(skip).limit(limit).all()


def create_user(db: Session, user: schemas.UserCreate):
    hashed_password = get_password_hash(user.password)
    db_user = models.User(
        email=user.email, 
        hashed_password=hashed_password, 
        is_active=user.is_active, 
        role_id=user.role_id
    )
    db.add(db_user)
    db.commit()
    db.refresh(db_user)
    return db_user


def get_roles(db: Session, skip: int = 0, limit: int = 100):
    return db.query(models.Role).offset(skip).limit(limit).all()


def create_role(db: Session, role: schemas.RoleCreate):
    db_role = models.Role(name=role.name)
    db.add(db_role)
    db.commit()
    db.refresh(db_role)
    return db_role

def get_appointments_by_user(db: Session, user_id: int, skip: int = 0, limit: int = 100, client_id: Optional[int] = None, date_start: Optional[str] = None, date_end: Optional[str] = None, title: Optional[str] = None):
    query = db.query(models.Appointment).filter(models.Appointment.owner_id == user_id)
    if client_id:
        query = query.filter(models.Appointment.client_id == client_id)
    if date_start:
        query = query.filter(models.Appointment.date >= date_start)
    if date_end:
        query = query.filter(models.Appointment.date <= date_end)
    if title:
        query = query.filter(models.Appointment.title.ilike(f"%{title}%"))
    return query.offset(skip).limit(limit).all()


def create_user_appointment(db: Session, appointment: schemas.AppointmentCreate, user_id: int):
    db_appointment = models.Appointment(
        title=appointment.title,
        date=appointment.date,
        description=appointment.description,
        owner_id=user_id,
        client_id=appointment.client_id
    )
    db.add(db_appointment)
    db.commit()
    db.refresh(db_appointment)
    return db_appointment


def update_appointment(db: Session, appointment_id: int, appointment: schemas.AppointmentCreate):
    db_appointment = db.query(models.Appointment).filter(models.Appointment.id == appointment_id).first()
    if db_appointment:
        for key, value in appointment.dict(exclude_unset=True).items():
            setattr(db_appointment, key, value)
        db.commit()
        db.refresh(db_appointment)
    return db_appointment


def delete_appointment(db: Session, appointment_id: int):
    db_appointment = db.query(models.Appointment).filter(models.Appointment.id == appointment_id).first()
    if db_appointment:
        db.delete(db_appointment)
        db.commit()
    return db_appointment


def get_clients(db: Session, skip: int = 0, limit: int = 100, name: Optional[str] = None, email: Optional[str] = None, phone: Optional[str] = None, notes: Optional[str] = None, last_contact_date: Optional[date] = None, total_revenue: Optional[float] = None):
    query = db.query(models.Client)
    if name:
        query = query.filter(models.Client.name.ilike(f"%{name}%"))
    if email:
        query = query.filter(models.Client.email.ilike(f"%{email}%"))
    if phone:
        query = query.filter(models.Client.phone.ilike(f"%{phone}%"))
    if notes:
        query = query.filter(models.Client.notes.ilike(f"%{notes}%"))
    if last_contact_date:
        query = query.filter(models.Client.last_contact_date == last_contact_date)
    if total_revenue:
        query = query.filter(models.Client.total_revenue >= total_revenue)
    return query.offset(skip).limit(limit).all()


def create_client(db: Session, client: schemas.ClientCreate):
    db_client = models.Client(
        name=client.name,
        email=client.email,
        phone=client.phone,
        notes=client.notes,
        last_contact_date=client.last_contact_date,
        total_revenue=client.total_revenue if client.total_revenue is not None else 0.0
    )
    db.add(db_client)
    db.commit()
    db.refresh(db_client)
    return db_client


def update_client(db: Session, client_id: int, client: schemas.ClientCreate):
    db_client = db.query(models.Client).filter(models.Client.id == client_id).first()
    if db_client:
        for key, value in client.dict(exclude_unset=True).items():
            setattr(db_client, key, value)
        db.commit()
        db.refresh(db_client)
    return db_client


def delete_client(db: Session, client_id: int):
    db_client = db.query(models.Client).filter(models.Client.id == client_id).first()
    if db_client:
        db.delete(db_client)
        db.commit()
    return db_client


def get_tasks(db: Session, skip: int = 0, limit: int = 100, is_completed: Optional[bool] = None, due_date_before: Optional[str] = None, client_id: Optional[int] = None, title: Optional[str] = None, description: Optional[str] = None, due_date_start: Optional[str] = None, due_date_end: Optional[str] = None):
    query = db.query(models.Task)
    if is_completed is not None:
        query = query.filter(models.Task.is_completed == is_completed)
    if due_date_before:
        query = query.filter(models.Task.due_date <= due_date_before)
    if client_id:
        query = query.filter(models.Task.client_id == client_id)
    if title:
        query = query.filter(models.Task.title.ilike(f"%{title}%"))
    if description:
        query = query.filter(models.Task.description.ilike(f"%{description}%"))
    if due_date_start:
        query = query.filter(models.Task.due_date >= due_date_start)
    if due_date_end:
        query = query.filter(models.Task.due_date <= due_date_end)
    return query.offset(skip).limit(limit).all()


def create_task(db: Session, task: schemas.TaskCreate):
    db_task = models.Task(
        title=task.title,
        description=task.description,
        due_date=task.due_date,
        is_completed=task.is_completed,
        client_id=task.client_id
    )
    db.add(db_task)
    db.commit()
    db.refresh(db_task)
    return db_task


def update_task(db: Session, task_id: int, task: schemas.TaskCreate):
    db_task = db.query(models.Task).filter(models.Task.id == task_id).first()
    if db_task:
        for key, value in task.dict(exclude_unset=True).items():
            setattr(db_task, key, value)
        db.commit()
        db.refresh(db_task)
    return db_task


def delete_task(db: Session, task_id: int):
    db_task = db.query(models.Task).filter(models.Task.id == task_id).first()
    if db_task:
        db.delete(db_task)
        db.commit()
    return db_task


def get_incomes(db: Session, user_id: int, skip: int = 0, limit: int = 100, status: Optional[str] = None, due_date_before: Optional[str] = None, client_id: Optional[int] = None, description: Optional[str] = None, date_start: Optional[str] = None, date_end: Optional[str] = None):
    query = db.query(models.Income).filter(models.Income.user_id == user_id)
    if status:
        query = query.filter(models.Income.status == status)
    if due_date_before:
        query = query.filter(models.Income.due_date <= due_date_before)
    if client_id:
        query = query.filter(models.Income.client_id == client_id)
    if description:
        query = query.filter(models.Income.description.ilike(f"%{description}%"))
    if date_start:
        query = query.filter(models.Income.date >= date_start)
    if date_end:
        query = query.filter(models.Income.date <= date_end)
    return query.offset(skip).limit(limit).all()


def create_user_income(db: Session, income: schemas.IncomeCreate, user_id: int):
    db_income = models.Income(
        amount=income.amount,
        description=income.description,
        date=income.date,
        due_date=income.due_date,
        status=income.status,
        user_id=user_id,
        category_id=income.category_id,
        client_id=income.client_id
    )
    db.add(db_income)
    db.commit()
    db.refresh(db_income)
    return db_income


def update_income(db: Session, income_id: int, income: schemas.IncomeCreate):
    db_income = db.query(models.Income).filter(models.Income.id == income_id).first()
    if db_income:
        for key, value in income.dict(exclude_unset=True).items():
            setattr(db_income, key, value)
        db.commit()
        db.refresh(db_income)
    return db_income


def delete_income(db: Session, income_id: int):
    db_income = db.query(models.Income).filter(models.Income.id == income_id).first()
    if db_income:
        db.delete(db_income)
        db.commit()
    return db_income


def get_expenses(db: Session, user_id: int, skip: int = 0, limit: int = 100, status: Optional[str] = None, due_date_before: Optional[str] = None, client_id: Optional[int] = None, description: Optional[str] = None, date_start: Optional[str] = None, date_end: Optional[str] = None):
    query = db.query(models.Expense).filter(models.Expense.user_id == user_id)
    if status:
        query = query.filter(models.Expense.status == status)
    if due_date_before:
        query = query.filter(models.Expense.due_date <= due_date_before)
    if client_id:
        query = query.filter(models.Expense.client_id == client_id)
    if description:
        query = query.filter(models.Expense.description.ilike(f"%{description}%"))
    if date_start:
        query = query.filter(models.Expense.date >= date_start)
    if date_end:
        query = query.filter(models.Expense.date <= date_end)
    return query.offset(skip).limit(limit).all()


def create_user_expense(db: Session, expense: schemas.ExpenseCreate, user_id: int):
    db_expense = models.Expense(
        amount=expense.amount,
        description=expense.description,
        date=expense.date,
        due_date=expense.due_date,
        status=expense.status,
        user_id=user_id,
        category_id=expense.category_id,
        client_id=expense.client_id
    )
    db.add(db_expense)
    db.commit()
    db.refresh(db_expense)
    return db_expense


def update_expense(db: Session, expense_id: int, expense: schemas.ExpenseCreate):
    db_expense = db.query(models.Expense).filter(models.Expense.id == expense_id).first()
    if db_expense:
        for key, value in expense.dict(exclude_unset=True).items():
            setattr(db_expense, key, value)
        db.commit()
        db.refresh(db_expense)
    return db_expense


def delete_expense(db: Session, expense_id: int):
    db_expense = db.query(models.Expense).filter(models.Expense.id == expense_id).first()
    if db_expense:
        db.delete(db_expense)
        db.commit()
    return db_expense


def create_user_alert(db: Session, alert: schemas.AlertCreate, user_id: int):
    db_alert = models.Alert(
        title=alert.title,
        description=alert.description,
        due_date=alert.due_date,
        is_read=alert.is_read,
        user_id=user_id,
        client_id=alert.client_id,
        event_type=alert.event_type,
        event_id=alert.event_id
    )
    db.add(db_alert)
    db.commit()
    db.refresh(db_alert)
    return db_alert


def get_user_alerts(db: Session, user_id: int, skip: int = 0, limit: int = 100, is_read: Optional[bool] = None, client_id: Optional[int] = None, due_date_before: Optional[date] = None):
    query = db.query(models.Alert).filter(models.Alert.user_id == user_id)
    if is_read is not None:
        query = query.filter(models.Alert.is_read == is_read)
    if client_id:
        query = query.filter(models.Alert.client_id == client_id)
    if due_date_before:
        query = query.filter(models.Alert.due_date <= due_date_before)
    return query.offset(skip).limit(limit).all()


def get_alert(db: Session, alert_id: int):
    return db.query(models.Alert).filter(models.Alert.id == alert_id).first()


def update_alert(db: Session, alert_id: int, alert: schemas.AlertCreate):
    db_alert = db.query(models.Alert).filter(models.Alert.id == alert_id).first()
    if db_alert:
        for key, value in alert.dict(exclude_unset=True).items():
            setattr(db_alert, key, value)
        db.commit()
        db.refresh(db_alert)
    return db_alert


def delete_alert(db: Session, alert_id: int):
    db_alert = db.query(models.Alert).filter(models.Alert.id == alert_id).first()
    if db_alert:
        db.delete(db_alert)
        db.commit()
    return db_alert


def get_categories(db: Session, skip: int = 0, limit: int = 100):
    return db.query(models.Category).offset(skip).limit(limit).all()


def create_category(db: Session, category: schemas.CategoryCreate):
    db_category = models.Category(name=category.name)
    db.add(db_category)
    db.commit()
    db.refresh(db_category)
    return db_category


def get_category_by_name(db: Session, name: str):
    return db.query(models.Category).filter(models.Category.name == name).first()


def get_category(db: Session, category_id: int):
    return db.query(models.Category).filter(models.Category.id == category_id).first()

def get_role_by_name(db: Session, name: str):
    return db.query(models.Role).filter(models.Role.name == name).first()

def create_alert_configuration(db: Session, config: schemas.AlertConfigurationCreate, user_id: int):
    db_config = models.AlertConfiguration(
        user_id=user_id,
        event_type=config.event_type,
        days_before_due=config.days_before_due,
        status_filter=config.status_filter,
        is_active=config.is_active
    )
    db.add(db_config)
    db.commit()
    db.refresh(db_config)
    return db_config

def get_alert_configuration(db: Session, config_id: int):
    return db.query(models.AlertConfiguration).filter(models.AlertConfiguration.id == config_id).first()

def get_alert_configurations(db: Session, user_id: int, skip: int = 0, limit: int = 100):
    return db.query(models.AlertConfiguration).filter(models.AlertConfiguration.user_id == user_id).offset(skip).limit(limit).all()

def update_alert_configuration(db: Session, config_id: int, config: schemas.AlertConfigurationCreate):
    db_config = db.query(models.AlertConfiguration).filter(models.AlertConfiguration.id == config_id).first()
    if db_config:
        for key, value in config.dict(exclude_unset=True).items():
            setattr(db_config, key, value)
        db.commit()
        db.refresh(db_config)
    return db_config

def delete_alert_configuration(db: Session, config_id: int):
    db_config = db.query(models.AlertConfiguration).filter(models.AlertConfiguration.id == config_id).first()
    if db_config:
        db.delete(db_config)
        db.commit()
    return db_config

def create_pipeline(db: Session, pipeline: schemas.PipelineCreate, user_id: int):
    db_pipeline = models.Pipeline(
        name=pipeline.name,
        user_id=user_id
    )
    db.add(db_pipeline)
    db.commit()
    db.refresh(db_pipeline)
    return db_pipeline

def get_pipeline(db: Session, pipeline_id: int):
    return db.query(models.Pipeline).filter(models.Pipeline.id == pipeline_id).first()

def get_pipelines(db: Session, user_id: int, skip: int = 0, limit: int = 100):
    return db.query(models.Pipeline).filter(models.Pipeline.user_id == user_id).offset(skip).limit(limit).all()

def update_pipeline(db: Session, pipeline_id: int, pipeline: schemas.PipelineCreate):
    db_pipeline = db.query(models.Pipeline).filter(models.Pipeline.id == pipeline_id).first()
    if db_pipeline:
        for key, value in pipeline.dict(exclude_unset=True).items():
            setattr(db_pipeline, key, value)
        db.commit()
        db.refresh(db_pipeline)
    return db_pipeline

def delete_pipeline(db: Session, pipeline_id: int):
    db_pipeline = db.query(models.Pipeline).filter(models.Pipeline.id == pipeline_id).first()
    if db_pipeline:
        db.delete(db_pipeline)
        db.commit()
    return db_pipeline

def create_stage(db: Session, stage: schemas.StageCreate, pipeline_id: int):
    db_stage = models.Stage(
        name=stage.name,
        order=stage.order,
        pipeline_id=pipeline_id
    )
    db.add(db_stage)
    db.commit()
    db.refresh(db_stage)
    return db_stage

def get_stage(db: Session, stage_id: int):
    return db.query(models.Stage).filter(models.Stage.id == stage_id).first()

def get_stages_by_pipeline(db: Session, pipeline_id: int, skip: int = 0, limit: int = 100):
    return db.query(models.Stage).filter(models.Stage.pipeline_id == pipeline_id).order_by(models.Stage.order).offset(skip).limit(limit).all()

def update_stage(db: Session, stage_id: int, stage: schemas.StageCreate):
    db_stage = db.query(models.Stage).filter(models.Stage.id == stage_id).first()
    if db_stage:
        for key, value in stage.dict(exclude_unset=True).items():
            setattr(db_stage, key, value)
        db.commit()
        db.refresh(db_stage)
    return db_stage

def delete_stage(db: Session, stage_id: int):
    db_stage = db.query(models.Stage).filter(models.Stage.id == stage_id).first()
    if db_stage:
        db.delete(db_stage)
        db.commit()
    return db_stage

def update_client_pipeline_stage(db: Session, client_id: int, pipeline_id: Optional[int] = None, stage_id: Optional[int] = None):
    db_client = db.query(models.Client).filter(models.Client.id == client_id).first()
    if db_client:
        if pipeline_id is not None:
            db_client.pipeline_id = pipeline_id
        if stage_id is not None:
            db_client.stage_id = stage_id
        db.commit()
        db.refresh(db_client)
    return db_client

def get_alerts(db: Session, user_id: int, skip: int = 0, limit: int = 100):
    alerts = []
    alert_configurations = get_alert_configurations(db, user_id)

    for config in alert_configurations:
        if not config.is_active:
            continue

        due_date_limit = (date.today() + timedelta(days=config.days_before_due)).strftime('%Y-%m-%d')

        if config.event_type == 'task':
            tasks_query = db.query(models.Task).filter(
                models.Task.due_date <= due_date_limit
            )
            if config.status_filter:
                tasks_query = tasks_query.filter(models.Task.is_completed == (config.status_filter.lower() == 'false'))
            
            tasks = tasks_query.all()
            for task in tasks:
                alerts.append(schemas.Alert(
                    id=0,
                    title=f"Task due soon: {task.title}",
                    description=task.description,
                    due_date=date.fromisoformat(task.due_date),
                    is_read=False,
                    user_id=user_id,
                    client_id=task.client_id,
                    event_type="task",
                    event_id=task.id
                ))
        elif config.event_type == 'income':
            incomes_query = db.query(models.Income).filter(
                models.Income.due_date <= due_date_limit
            )
            if config.status_filter:
                incomes_query = incomes_query.filter(models.Income.status == config.status_filter)
            
            incomes = incomes_query.all()
            for income in incomes:
                alerts.append(schemas.Alert(
                    id=0,
                    title=f"Income due soon: {income.description}",
                    description=income.description,
                    due_date=date.fromisoformat(income.due_date),
                    is_read=False,
                    user_id=user_id,
                    client_id=income.client_id,
                    event_type="income",
                    event_id=income.id
                ))
        elif config.event_type == 'expense':
            expenses_query = db.query(models.Expense).filter(
                models.Expense.due_date <= due_date_limit
            )
            if config.status_filter:
                expenses_query = expenses_query.filter(models.Expense.status == config.status_filter)
            
            expenses = expenses_query.all()
            for expense in expenses:
                alerts.append(schemas.Alert(
                    id=0,
                    title=f"Expense due soon: {expense.description}",
                    description=expense.description,
                    due_date=date.fromisoformat(expense.due_date),
                    is_read=False,
                    user_id=user_id,
                    client_id=expense.client_id,
                    event_type="expense",
                    event_id=expense.id
                ))

    return alerts[skip:skip+limit]

def get_client_history(db: Session, client_id: int, skip: int = 0, limit: int = 100):
    # Obtener todos los eventos para el cliente
    appointments = db.query(models.Appointment).filter(models.Appointment.client_id == client_id).all()
    tasks = db.query(models.Task).filter(models.Task.client_id == client_id).all()
    incomes = db.query(models.Income).filter(models.Income.client_id == client_id).all()
    expenses = db.query(models.Expense).filter(models.Expense.client_id == client_id).all()

    # Unificar los eventos en una sola lista
    history = []
    for item in appointments:
        history.append(schemas.ClientHistoryEvent(
            event_type="appointment",
            event_id=item.id,
            title=item.title,
            date=item.date,
            description=item.description
        ))
    for item in tasks:
        history.append(schemas.ClientHistoryEvent(
            event_type="task",
            event_id=item.id,
            title=item.title,
            date=item.due_date,
            description=item.description
        ))
    for item in incomes:
        history.append(schemas.ClientHistoryEvent(
            event_type="income",
            event_id=item.id,
            title=f"Income: {item.amount}",
            date=item.date,
            description=item.description
        ))
    for item in expenses:
        history.append(schemas.ClientHistoryEvent(
            event_type="expense",
            event_id=item.id,
            title=f"Expense: {item.amount}",
            date=item.date,
            description=item.description
        ))

    # Ordenar el historial por fecha
    history.sort(key=lambda x: x.date, reverse=True)

    # Aplicar paginación
    return history[skip:skip+limit]