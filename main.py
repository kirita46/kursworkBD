import csv
import io
from datetime import date, datetime
from typing import Any
from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from pydantic import BaseModel
from db import get_conn
from auth import current_user, make_token

app = FastAPI(title="HR Agency API", version="2.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class LoginRequest(BaseModel):
    username: str
    password: str


class ChangePasswordRequest(BaseModel):
    old_password: str
    new_password: str


class SQLRequest(BaseModel):
    sql: str


# ---------------------------------------------------------------------------
# Вспомогательные функции для безопасной подстановки идентификаторов.
# Имена таблиц и колонок в БД "hr-agency" кириллические и содержат пробелы,
# поэтому они всегда заключаются в двойные кавычки.
# ---------------------------------------------------------------------------
def qi(name: str) -> str:
    return '"' + name.replace('"', '""') + '"'


def qcols(names: list[str]) -> str:
    return ", ".join(qi(c) for c in names)


CANDIDATE_FIO = (
    '("Фамилия" || \' \' || "Имя" || COALESCE(\' \' || "Отчество", \'\'))'
)
VACANCY_LABEL = (
    '(\'Вакансия #\' || id::text || \' — \' || "Уровень зарплаты"::text || \' руб.\')'
)
CONTRACT_LABEL = '("номер договора" || \' от \' || "дата назначения"::text)'
BENEFIT_LABEL = '("Величина пособия"::text || \' руб.\')'

# ---------------------------------------------------------------------------
# Описание сущностей. Ключи (city, candidate, ...) используются в URL и
# остаются латинскими, а table/columns — реальные имена объектов PostgreSQL.
# ---------------------------------------------------------------------------
TABLES: dict[str, dict[str, Any]] = {
    # ---------------------- справочники ----------------------
    "city": {
        "title": "Города", "table": "Город", "pk": "id",
        "columns": ["id", "Название города"],
        "labels": {"id": "ID", "Название города": "Название города"},
        "editable": ["Название города"], "required": ["Название города"],
        "defaults": {}, "search": ["Название города"],
    },
    "street": {
        "title": "Улицы", "table": "Улица", "pk": "id",
        "columns": ["id", "Название улицы"],
        "labels": {"id": "ID", "Название улицы": "Название улицы"},
        "editable": ["Название улицы"], "required": ["Название улицы"],
        "defaults": {}, "search": ["Название улицы"],
    },
    "specialization": {
        "title": "Специализации", "table": "Специализация", "pk": "id",
        "columns": ["id", "Название специализации"],
        "labels": {"id": "ID", "Название специализации": "Специализация"},
        "editable": ["Название специализации"], "required": ["Название специализации"],
        "defaults": {}, "search": ["Название специализации"],
    },
    "vacancy_type": {
        "title": "Типы вакансий", "table": "Тип вакансии", "pk": "id",
        "columns": ["id", "Наименование типа"],
        "labels": {"id": "ID", "Наименование типа": "Тип вакансии"},
        "editable": ["Наименование типа"], "required": ["Наименование типа"],
        "defaults": {}, "search": ["Наименование типа"],
    },
    "profession": {
        "title": "Профессии", "table": "Профессия", "pk": "id",
        "columns": ["id", "Наименование профессии"],
        "labels": {"id": "ID", "Наименование профессии": "Профессия"},
        "editable": ["Наименование профессии"], "required": ["Наименование профессии"],
        "defaults": {}, "search": ["Наименование профессии"],
    },
    "position_ref": {
        "title": "Должности", "table": "Должность", "pk": "id",
        "columns": ["id", "Наименование должности"],
        "labels": {"id": "ID", "Наименование должности": "Должность"},
        "editable": ["Наименование должности"], "required": ["Наименование должности"],
        "defaults": {}, "search": ["Наименование должности"],
    },
    "qualification": {
        "title": "Квалификации", "table": "Квалификация", "pk": "id",
        "columns": ["id", "Уровень квалификации"],
        "labels": {"id": "ID", "Уровень квалификации": "Уровень квалификации"},
        "editable": ["Уровень квалификации"], "required": ["Уровень квалификации"],
        "defaults": {}, "search": ["Уровень квалификации"],
    },
    "department": {
        "title": "Подразделения", "table": "Структурное подразделение", "pk": "id",
        "columns": ["id", "Название подразделения"],
        "labels": {"id": "ID", "Название подразделения": "Подразделение"},
        "editable": ["Название подразделения"], "required": ["Название подразделения"],
        "defaults": {}, "search": ["Название подразделения"],
    },
    "event_type": {
        "title": "Виды мероприятий", "table": "Вид мероприятия", "pk": "id",
        "columns": ["id", "Наименование мероприятия"],
        "labels": {"id": "ID", "Наименование мероприятия": "Вид мероприятия"},
        "editable": ["Наименование мероприятия"], "required": ["Наименование мероприятия"],
        "defaults": {}, "search": ["Наименование мероприятия"],
    },
    "dismissal_reason": {
        "title": "Причины увольнения", "table": "Причина увольнения", "pk": "id",
        "columns": ["id", "Описание причины увольнения"],
        "labels": {"id": "ID", "Описание причины увольнения": "Причина увольнения"},
        "editable": ["Описание причины увольнения"], "required": ["Описание причины увольнения"],
        "defaults": {}, "search": ["Описание причины увольнения"],
    },
    "university": {
        "title": "Университеты", "table": "Университет", "pk": "id",
        "columns": ["id", "Название университета"],
        "labels": {"id": "ID", "Название университета": "Университет"},
        "editable": ["Название университета"], "required": ["Название университета"],
        "defaults": {}, "search": ["Название университета"],
    },
    "faculty": {
        "title": "Факультеты", "table": "Факультет", "pk": "id",
        "columns": ["id", "Название Факультета", "id_Университет"],
        "labels": {"id": "ID", "Название Факультета": "Факультет", "id_Университет": "Университет"},
        "editable": ["Название Факультета", "id_Университет"],
        "required": ["Название Факультета", "id_Университет"],
        "defaults": {}, "search": ["Название Факультета"],
    },
    "specialty": {
        "title": "Специальности", "table": "Специальность", "pk": "id",
        "columns": ["id", "Название специальности", "id_Факультет"],
        "labels": {"id": "ID", "Название специальности": "Специальность", "id_Факультет": "Факультет"},
        "editable": ["Название специальности", "id_Факультет"],
        "required": ["Название специальности", "id_Факультет"],
        "defaults": {}, "search": ["Название специальности"],
    },

    # ---------------------- основные таблицы ----------------------
    "employer": {
        "title": "Работодатели", "table": "Работодатель", "pk": "id",
        "columns": [
            "id", "Название компании", "id_Город", "id_Улица", "ИНН",
            "Аббревиатура", "Номер дома", "Телефон отдела кадров",
            "E-mail компании", "Фамилия инспектора по кадрам",
            "Имя инспектора по кадрам", "Отчество инспектора по кадрам",
            "Код_по_ОК_028-2012",
        ],
        "labels": {
            "id": "ID", "Название компании": "Компания", "ИНН": "ИНН",
            "Аббревиатура": "Аббревиатура", "Номер дома": "Дом",
            "Телефон отдела кадров": "Телефон", "E-mail компании": "E-mail",
            "Фамилия инспектора по кадрам": "Фамилия инспектора",
            "Имя инспектора по кадрам": "Имя инспектора",
            "Отчество инспектора по кадрам": "Отчество инспектора",
            "Код_по_ОК_028-2012": "ОК 028-2012",
            "id_Город": "Город", "id_Улица": "Улица",
        },
        "editable": [
            "Название компании", "ИНН", "Аббревиатура", "Номер дома",
            "Телефон отдела кадров", "E-mail компании",
            "Фамилия инспектора по кадрам", "Имя инспектора по кадрам",
            "Отчество инспектора по кадрам", "Код_по_ОК_028-2012",
            "id_Город", "id_Улица",
        ],
        "required": [
            "Название компании", "ИНН", "Аббревиатура", "Номер дома",
            "Телефон отдела кадров", "E-mail компании",
            "Фамилия инспектора по кадрам", "Имя инспектора по кадрам",
            "Код_по_ОК_028-2012", "id_Город", "id_Улица",
        ],
        "defaults": {"Аббревиатура": "ООО"},
        "search": ["Название компании", "ИНН", "E-mail компании", "Фамилия инспектора по кадрам"],
    },
    "candidate": {
        "title": "Кандидаты", "table": "Кандидат", "pk": "id",
        "columns": [
            "id", "Фамилия", "Имя", "id_Город", "id_Улица",
            "id_Специализация", "Отчество", "Дата рождения", "Пол",
            "Телефон", "E-mail", "Опыт работы", "Минимальная зарплата",
            "Статус", "Дата регистрации", "Номер дома",
        ],
        "labels": {
            "id": "ID", "Фамилия": "Фамилия", "Имя": "Имя", "Отчество": "Отчество",
            "Дата рождения": "Дата рождения", "Пол": "Пол", "Телефон": "Телефон",
            "E-mail": "E-mail", "Опыт работы": "Опыт работы",
            "Минимальная зарплата": "Мин. зарплата", "Статус": "Статус",
            "Дата регистрации": "Дата регистрации", "Номер дома": "Дом",
            "id_Город": "Город", "id_Улица": "Улица",
            "id_Специализация": "Специализация",
        },
        "editable": [
            "Фамилия", "Имя", "Отчество", "Дата рождения", "Пол", "Телефон",
            "E-mail", "Опыт работы", "Минимальная зарплата", "Статус",
            "Дата регистрации", "Номер дома", "id_Город", "id_Улица",
            "id_Специализация",
        ],
        "required": [
            "Фамилия", "Имя", "Дата рождения", "Пол", "Телефон", "E-mail",
            "Минимальная зарплата", "Номер дома", "id_Город", "id_Улица",
        ],
        "defaults": {
            "Статус": "основной", "Пол": "Мужской", "Минимальная зарплата": 0,
            "Опыт работы": "Без опыта", "Дата регистрации": "__today__",
        },
        "search": ["Фамилия", "Имя", "Отчество", "Телефон", "E-mail", "Статус"],
    },
    "vacancy": {
        "title": "Вакансии", "table": "Вакансии", "pk": "id",
        "columns": [
            "id", "id_Работодатель", "id_Тип_вакансии", "Уровень зарплаты",
            "Количество рабочих мест", "Ограничения по полу",
            "Ограничения по возрасту", "Ограничения по образованию",
            "Опыт работы требования", "Условие труда",
        ],
        "labels": {
            "id": "ID", "Количество рабочих мест": "Рабочих мест",
            "Ограничения по полу": "Ограничение по полу",
            "Ограничения по возрасту": "Возраст",
            "Ограничения по образованию": "Образование",
            "Опыт работы требования": "Требования к опыту",
            "Условие труда": "Условия труда", "Уровень зарплаты": "Зарплата",
            "id_Работодатель": "Работодатель", "id_Тип_вакансии": "Тип вакансии",
        },
        "editable": [
            "Количество рабочих мест", "Ограничения по полу",
            "Ограничения по возрасту", "Ограничения по образованию",
            "Опыт работы требования", "Условие труда", "Уровень зарплаты",
            "id_Работодатель", "id_Тип_вакансии",
        ],
        "required": [
            "Количество рабочих мест", "Уровень зарплаты",
            "id_Работодатель", "id_Тип_вакансии",
        ],
        "defaults": {
            "Количество рабочих мест": 1, "Ограничения по полу": "Нет",
            "Ограничения по возрасту": "Нет", "Ограничения по образованию": "Нет",
            "Опыт работы требования": "Без опыта", "Условие труда": "Полный день",
            "Уровень зарплаты": 50000,
        },
        "search": [
            "Ограничения по полу", "Ограничения по образованию",
            "Опыт работы требования", "Условие труда",
        ],
    },
    "contract": {
        "title": "Договоры", "table": "Договор", "pk": "id",
        "columns": ["id", "id_работодатель", "номер договора", "дата назначения"],
        "labels": {
            "id": "ID", "id_работодатель": "Работодатель",
            "дата назначения": "Дата", "номер договора": "Номер договора",
        },
        "editable": ["id_работодатель", "дата назначения", "номер договора"],
        "required": ["id_работодатель", "номер договора"],
        "defaults": {"дата назначения": "__today__"},
        "search": ["номер договора"],
    },
    "benefit": {
        "title": "Пособия", "table": "Пособие", "pk": "id",
        "columns": ["id", "Величина пособия"],
        "labels": {"id": "ID", "Величина пособия": "Величина пособия"},
        "editable": ["Величина пособия"], "required": ["Величина пособия"],
        "defaults": {"Величина пособия": 0}, "search": [],
    },
    "receipt": {
        "title": "Квитанции", "table": "Квитанция об оплате", "pk": "id",
        "columns": ["id", "id_Кандидат", "Номер квитанции", "Год квитанции"],
        "labels": {
            "id": "ID", "Номер квитанции": "Номер квитанции",
            "Год квитанции": "Год", "id_Кандидат": "Кандидат",
        },
        "editable": ["Номер квитанции", "Год квитанции", "id_Кандидат"],
        "required": ["Номер квитанции", "Год квитанции", "id_Кандидат"],
        "defaults": {"Год квитанции": "__year__"},
        "search": ["Номер квитанции", "Год квитанции"],
    },
    "employment": {
        "title": "Трудоустройства", "table": "Трудоустройство", "pk": "id",
        "columns": ["id", "id_кандидат", "id_договор", "дата трудоустройства", "статус"],
        "labels": {
            "id": "ID", "id_договор": "Договор", "id_кандидат": "Кандидат",
            "дата трудоустройства": "Дата трудоустройства", "статус": "Статус",
        },
        "editable": ["id_договор", "id_кандидат", "дата трудоустройства", "статус"],
        "required": ["id_договор", "id_кандидат"],
        "defaults": {"дата трудоустройства": "__today__", "статус": "активен"},
        "search": ["статус"],
    },
    "work_record": {
        "title": "Трудовые книжки", "table": "Запись в трудовой книжке", "pk": "id",
        "columns": [
            "id", "id_Кандидат", "id_Должность", "Дата документа основания",
            "Вид документа основания", "Номер документа основания",
            "Номер договора", "Год договора", "id_Профессия",
            "id_Специальность", "id_Квалификация",
            "id_Структурное_подразделение", "id_Вид_мероприятия",
            "id_Причина_увольнения",
        ],
        "labels": {
            "id": "ID", "Номер документа основания": "Номер документа",
            "Номер договора": "Номер договора", "Год договора": "Год договора",
            "Дата документа основания": "Дата документа",
            "Вид документа основания": "Вид документа",
            "id_Кандидат": "Кандидат", "id_Должность": "Должность",
            "id_Профессия": "Профессия", "id_Специальность": "Специальность",
            "id_Квалификация": "Квалификация",
            "id_Структурное_подразделение": "Подразделение",
            "id_Вид_мероприятия": "Вид мероприятия",
            "id_Причина_увольнения": "Причина увольнения",
        },
        "editable": [
            "Номер документа основания", "Номер договора", "Год договора",
            "Дата документа основания", "Вид документа основания", "id_Кандидат",
            "id_Должность", "id_Профессия", "id_Специальность", "id_Квалификация",
            "id_Структурное_подразделение", "id_Вид_мероприятия",
            "id_Причина_увольнения",
        ],
        "required": [
            "Номер документа основания", "Дата документа основания",
            "Вид документа основания", "id_Кандидат", "id_Должность",
            "id_Профессия", "id_Вид_мероприятия",
        ],
        "defaults": {
            "Дата документа основания": "__today__",
            "Вид документа основания": "Трудовой договор", "Год договора": "__year__",
        },
        "search": [
            "Номер документа основания", "Номер договора",
            "Вид документа основания",
        ],
    },
    "archive_record": {
        "title": "Архив", "table": "Архив", "pk": "id",
        "columns": [
            "id", "id_Кандидат", "Дата перевода", "Фамилия", "Имя",
            "Отчество", "Операция",
        ],
        "labels": {
            "id": "ID", "Дата перевода": "Дата перевода", "Фамилия": "Фамилия",
            "Имя": "Имя", "Отчество": "Отчество", "Операция": "Операция",
            "id_Кандидат": "Кандидат",
        },
        "editable": [
            "Дата перевода", "Фамилия", "Имя", "Отчество",
            "Операция", "id_Кандидат",
        ],
        "required": ["Фамилия", "Имя", "Операция", "id_Кандидат"],
        "defaults": {"Дата перевода": "__today__", "Операция": "Перевод"},
        "search": ["Фамилия", "Имя", "Отчество", "Операция"],
    },
    "university_candidate": {
        "title": "Образование кандидатов", "table": "Университет_Кандидат", "pk": "id",
        "columns": ["id", "id_Кандидат", "id_Универ", "год_окончания"],
        "labels": {
            "id": "ID", "id_Универ": "Университет",
            "id_Кандидат": "Кандидат", "год_окончания": "Год окончания",
        },
        "editable": ["id_Универ", "id_Кандидат", "год_окончания"],
        "required": ["id_Универ", "id_Кандидат"],
        "defaults": {"год_окончания": "__year__"}, "search": ["год_окончания"],
    },
    "candidate_specialty": {
        "title": "Специальности кандидатов", "table": "СПЕЦИАЛЬНОСТЬ_КАНДИДАТА", "pk": "id",
        "columns": ["id", "int_кандидат", "int_специальность"],
        "labels": {
            "id": "ID", "int_кандидат": "Кандидат",
            "int_специальность": "Специализация",
        },
        "editable": ["int_кандидат", "int_специальность"],
        "required": ["int_кандидат", "int_специальность"],
        "defaults": {}, "search": [],
    },
    "vacancy_type_link": {
        "title": "Связь вакансий и типов", "table": "ВАКАНСИЯТИПВАКАНЦИИ", "pk": "id",
        "columns": ["id", "int_вакансия", "int_тип_вакансии"],
        "labels": {
            "id": "ID", "int_вакансия": "Вакансия",
            "int_тип_вакансии": "Тип вакансии",
        },
        "editable": ["int_вакансия", "int_тип_вакансии"],
        "required": ["int_вакансия", "int_тип_вакансии"],
        "defaults": {}, "search": [],
    },
    "application": {
        "title": "Отклики на вакансии", "table": "Отклик на вакансию", "pk": "id",
        "columns": ["id", "FK2_id_Кандидат", "FK1_вакансия"],
        "labels": {
            "id": "ID", "FK1_вакансия": "Вакансия",
            "FK2_id_Кандидат": "Кандидат",
        },
        "editable": ["FK1_вакансия", "FK2_id_Кандидат"],
        "required": ["FK1_вакансия", "FK2_id_Кандидат"],
        "defaults": {}, "search": [],
    },
    "candidate_benefit": {
        "title": "Назначенные пособия", "table": "КАНДИДАТ_ПОСОБИЕ", "pk": "id",
        "columns": ["id", "int_кандидат", "id_пособие", "дата_назначения"],
        "labels": {
            "id": "ID", "int_кандидат": "Кандидат",
            "id_пособие": "Пособие", "дата_назначения": "Дата назначения",
        },
        "editable": ["int_кандидат", "id_пособие", "дата_назначения"],
        "required": ["int_кандидат", "id_пособие"],
        "defaults": {"дата_назначения": "__today__"},
        "search": ["дата_назначения"],
    },
}

# ---------------------------------------------------------------------------
# Справочные значения для внешних ключей.
# key = имя колонки в таблице; value = (таблица, колонка id, выражение подписи)
# ---------------------------------------------------------------------------
LOOKUPS: dict[str, tuple[str, str, str]] = {
    "id_Город": ("Город", "id", '"Название города"'),
    "id_Улица": ("Улица", "id", '"Название улицы"'),
    "id_Специализация": ("Специализация", "id", '"Название специализации"'),
    "id_Университет": ("Университет", "id", '"Название университета"'),
    "id_Факультет": ("Факультет", "id", '"Название Факультета"'),
    "id_Работодатель": ("Работодатель", "id", '"Название компании"'),
    "id_Тип_вакансии": ("Тип вакансии", "id", '"Наименование типа"'),
    "id_кандидат": ("Кандидат", "id", CANDIDATE_FIO),
    "id_Кандидат": ("Кандидат", "id", CANDIDATE_FIO),
    "int_кандидат": ("Кандидат", "id", CANDIDATE_FIO),
    "FK2_id_Кандидат": ("Кандидат", "id", CANDIDATE_FIO),
    "id_договор": ("Договор", "id", CONTRACT_LABEL),
    "FK1_вакансия": ("Вакансии", "id", VACANCY_LABEL),
    "int_вакансия": ("Вакансии", "id", VACANCY_LABEL),
    "id_Должность": ("Должность", "id", '"Наименование должности"'),
    "id_Профессия": ("Профессия", "id", '"Наименование профессии"'),
    "id_Специальность": ("Специальность", "id", '"Название специальности"'),
    "id_Квалификация": ("Квалификация", "id", '"Уровень квалификации"'),
    "id_Структурное_подразделение": (
        "Структурное подразделение", "id", '"Название подразделения"'
    ),
    "id_Вид_мероприятия": ("Вид мероприятия", "id", '"Наименование мероприятия"'),
    "id_Причина_увольнения": (
        "Причина увольнения", "id", '"Описание причины увольнения"'
    ),
    "id_пособие": ("Пособие", "id", BENEFIT_LABEL),
    "int_специальность": ("Специализация", "id", '"Название специализации"'),
    "int_тип_вакансии": ("Тип вакансии", "id", '"Наименование типа"'),
}

REFERENCE_ENTITIES = {
    "city", "street", "specialization", "vacancy_type", "profession",
    "position_ref", "qualification", "department", "event_type",
    "dismissal_reason", "university", "faculty", "specialty",
}

LINK_ENTITIES = {
    "university_candidate", "candidate_specialty", "vacancy_type_link",
    "application", "candidate_benefit",
}


def entity_group(key: str) -> str:
    if key in REFERENCE_ENTITIES:
        return "Справочники"
    if key in LINK_ENTITIES:
        return "Таблицы связей"
    return "Основные таблицы"

ROLE_ACCESS = {
    "admin": {
        "read": set(TABLES.keys()),
        "write": set(TABLES.keys()),
        "docs": True,
        "users": True,
    },
    "manager": {
        "read": set(TABLES.keys()),
        "write": set(TABLES.keys()) - {"benefit", "candidate_benefit"},
        "docs": True,
        "users": False,
    },
    "viewer": {
        "read": set(TABLES.keys()),
        "write": set(),
        "docs": True,
        "users": False,
    },
}

PRESET_DOCS = [
    {
        "id": "candidates_active",
        "title": "Активные кандидаты",
        "sql": (
            'SELECT c.id, c."Фамилия" || \' \' || c."Имя" || '
            'COALESCE(\' \' || c."Отчество", \'\') AS "ФИО", c."Телефон", '
            'c."E-mail", c."Статус", c."Минимальная зарплата", '
            'g."Название города" AS "Город" '
            'FROM "Кандидат" c '
            'LEFT JOIN "Город" g ON g.id = c."id_Город" '
            'WHERE c."Статус" = \'основной\' ORDER BY c."Фамилия";'
        ),
    },
    {
        "id": "vacancies_report",
        "title": "Вакансии по работодателям",
        "sql": (
            'SELECT v.id, e."Название компании" AS "Работодатель", '
            't."Наименование типа" AS "Тип вакансии", '
            'v."Количество рабочих мест", v."Уровень зарплаты", '
            'v."Условие труда" '
            'FROM "Вакансии" v '
            'JOIN "Работодатель" e ON e.id = v."id_Работодатель" '
            'JOIN "Тип вакансии" t ON t.id = v."id_Тип_вакансии" '
            'ORDER BY v."Уровень зарплаты" DESC;'
        ),
    },
    {
        "id": "contracts_2026",
        "title": "Договоры за 2026 год",
        "sql": (
            'SELECT d.id, d."номер договора" AS "Договор", d."дата назначения", '
            'e."Название компании" AS "Работодатель" '
            'FROM "Договор" d JOIN "Работодатель" e ON e.id = d."id_работодатель" '
            'WHERE EXTRACT(YEAR FROM d."дата назначения") = 2026 '
            'ORDER BY d."дата назначения";'
        ),
    },
    {
        "id": "employment_report",
        "title": "Трудоустройства кандидатов",
        "sql": (
            'SELECT tr.id, c."Фамилия" || \' \' || c."Имя" AS "Кандидат", '
            'e."Название компании" AS "Работодатель", d."номер договора" AS "Договор", '
            'tr."дата трудоустройства", tr."статус" '
            'FROM "Трудоустройство" tr '
            'JOIN "Кандидат" c ON c.id = tr."id_кандидат" '
            'JOIN "Договор" d ON d.id = tr."id_договор" '
            'JOIN "Работодатель" e ON e.id = d."id_работодатель" '
            'ORDER BY tr."дата трудоустройства" DESC;'
        ),
    },
    {
        "id": "higher_education",
        "title": "Кандидаты с высшим образованием",
        "sql": (
            'SELECT id, "Фамилия", "Имя", "Отчество", "Телефон", "E-mail", "Статус" '
            'FROM v_candidates_higher_education ORDER BY "Фамилия";'
        ),
    },
    {
        "id": "middle_salary",
        "title": "Вакансии со средней зарплатой",
        "sql": (
            'SELECT v.id, e."Название компании" AS "Работодатель", '
            'v."Уровень зарплаты", v."Количество рабочих мест" '
            'FROM mv_vacancies_middle_salary v '
            'JOIN "Работодатель" e ON e.id = v."id_Работодатель" '
            'ORDER BY v."Уровень зарплаты" DESC;'
        ),
    },
]


def _normalize_value(v):
    if v == "__today__":
        return date.today().isoformat()
    if v == "__year__":
        return date.today().year
    return v


def _row_to_jsonable(row: dict):
    out = {}
    for k, v in row.items():
        if isinstance(v, (datetime, date)):
            out[k] = v.isoformat()
        else:
            try:
                out[k] = float(v) if v.__class__.__name__ == "Decimal" else v
            except Exception:
                out[k] = str(v)
    return out


def ensure_table_access(entity: str, user: dict, write=False):
    if entity not in TABLES:
        raise HTTPException(404, "Unknown entity")
    role = user["role"]
    access = ROLE_ACCESS.get(role, ROLE_ACCESS["viewer"])
    allowed = access["write"] if write else access["read"]
    if entity not in allowed:
        raise HTTPException(403, "Access denied for this entity")


def log_action(conn, user_id, action, details=""):
    conn.execute(
        "INSERT INTO audit_log(user_id, action, details) VALUES (%s,%s,%s)",
        (user_id, action, details),
    )


def db_error_message(exc: Exception) -> str:
    text = str(exc)
    low = text.lower()
    if "duplicate key" in low:
        return "Такая запись уже существует. Проверьте уникальные поля (ИНН, номер договора, название и т.п.)."
    if "violates check constraint" in low:
        return "Данные не прошли проверку ограничений БД (пол, статус, телефон, e-mail, ИНН, даты или суммы)."
    if "violates foreign key" in low:
        return "Связанная запись не найдена или ещё используется в других таблицах."
    if "invalid input syntax for type date" in low:
        return "Неверный формат даты. Используйте ГГГГ-ММ-ДД."
    if "invalid input syntax for type integer" in low or "invalid input syntax for type numeric" in low:
        return "В числовое поле введено нечисловое значение."
    if "not-null" in low:
        return "Не заполнено обязательное поле."
    if "value too long" in low:
        return "Слишком длинное значение для одного из полей."
    if "read-only transaction" in low:
        return "В разделе «Документы» разрешены только запросы на чтение."
    return text.splitlines()[0]


# ---------------------------------------------------------------------------
# Аутентификация
# ---------------------------------------------------------------------------
@app.post("/api/login")
def login(req: LoginRequest):
    with get_conn() as conn:
        row = conn.execute(
            """SELECT u.id, u.username, u.full_name, u.password_hash, u.is_active,
                      r.name AS role
               FROM app_user u JOIN app_role r ON r.id = u.role_id
               WHERE u.username = %s""",
            (req.username.strip(),),
        ).fetchone()
        if not row or not row["is_active"]:
            raise HTTPException(401, "Неверный логин или пароль")
        ok = conn.execute(
            "SELECT (crypt(%s, %s) = %s) AS ok",
            (req.password, row["password_hash"], row["password_hash"]),
        ).fetchone()["ok"]
        if not ok:
            raise HTTPException(401, "Неверный логин или пароль")
        conn.execute(
            "UPDATE app_user SET last_login = NOW() WHERE id = %s", (row["id"],)
        )
        log_action(conn, row["id"], "login", f"user={row['username']}")
        conn.commit()
        token = make_token(
            {
                "id": row["id"],
                "username": row["username"],
                "role": row["role"],
                "full_name": row["full_name"],
            }
        )
        return {
            "token": token,
            "user": {
                "id": row["id"],
                "username": row["username"],
                "full_name": row["full_name"],
                "role": row["role"],
            },
        }


@app.get("/api/me")
def me(user=Depends(current_user)):
    return {"user": user}


@app.post("/api/change-password")
def change_password(req: ChangePasswordRequest, user=Depends(current_user)):
    if len(req.new_password) < 6:
        raise HTTPException(400, "Новый пароль должен быть не короче 6 символов")
    with get_conn() as conn:
        row = conn.execute(
            "SELECT password_hash FROM app_user WHERE id = %s", (user["id"],)
        ).fetchone()
        ok = conn.execute(
            "SELECT (crypt(%s, %s) = %s) AS ok",
            (req.old_password, row["password_hash"], row["password_hash"]),
        ).fetchone()["ok"]
        if not ok:
            raise HTTPException(400, "Старый пароль неверен")
        conn.execute(
            "UPDATE app_user SET password_hash = crypt(%s, gen_salt('bf')) WHERE id = %s",
            (req.new_password, user["id"]),
        )
        log_action(conn, user["id"], "change_password")
        conn.commit()
    return {"ok": True}


# ---------------------------------------------------------------------------
# Метаданные и справочники
# ---------------------------------------------------------------------------
@app.get("/api/meta")
def meta(user=Depends(current_user)):
    access = ROLE_ACCESS.get(user["role"], ROLE_ACCESS["viewer"])
    entities = [
        {
            "entity": k,
            "title": t["title"],
            "group": entity_group(k),
            "can_write": k in access["write"],
        }
        for k, t in TABLES.items()
        if k in access["read"]
    ]
    return {
        "user": user,
        "entities": entities,
        "can_docs": access["docs"],
        "can_users": access["users"],
        "lookups": {
            k: {"table": v[0], "id": v[1], "label": v[2]}
            for k, v in LOOKUPS.items()
        },
    }


@app.get("/api/lookups/{field}")
def lookup(field: str, user=Depends(current_user)):
    if field not in LOOKUPS:
        raise HTTPException(404, "Lookup not found")
    table, id_col, label_expr = LOOKUPS[field]
    sql = f"SELECT {qi(id_col)} AS id, {label_expr} AS label FROM {qi(table)} ORDER BY label"
    with get_conn() as conn:
        rows = conn.execute(sql).fetchall()
    return {"items": [_row_to_jsonable(r) for r in rows]}


# ---------------------------------------------------------------------------
# Универсальный CRUD
# ---------------------------------------------------------------------------
@app.get("/api/entities/{entity}")
def list_entity(
    entity: str,
    q: str = "",
    sort: str = "",
    order: str = "asc",
    user=Depends(current_user),
):
    ensure_table_access(entity, user, write=False)
    t = TABLES[entity]
    cols = t["columns"]
    sort_col = sort if sort in cols else t["pk"]
    ord_sql = "DESC" if order.lower() == "desc" else "ASC"
    params: list[Any] = []
    where = ""
    if q.strip():
        like_cols = [c for c in t["search"] if c in cols]
        if like_cols:
            where = "WHERE " + " OR ".join(
                [f"CAST({qi(c)} AS TEXT) ILIKE %s" for c in like_cols]
            )
            params = [f"%{q.strip()}%"] * len(like_cols)
    sql = (
        f"SELECT {qcols(cols)} FROM {qi(t['table'])} {where} "
        f"ORDER BY {qi(sort_col)} {ord_sql} LIMIT 500"
    )
    with get_conn() as conn:
        rows = conn.execute(sql, params).fetchall()
    defaults = {k: _normalize_value(v) for k, v in t["defaults"].items()}
    return {
        "entity": entity,
        "title": t["title"],
        "columns": cols,
        "labels": t["labels"],
        "editable": t["editable"],
        "required": t["required"],
        "defaults": defaults,
        "rows": [_row_to_jsonable(r) for r in rows],
        "lookups": {c: LOOKUPS[c][0] for c in cols if c in LOOKUPS},
    }


@app.post("/api/entities/{entity}")
def create_entity(entity: str, payload: dict, user=Depends(current_user)):
    ensure_table_access(entity, user, write=True)
    t = TABLES[entity]
    data = {k: payload.get(k) for k in t["editable"]}
    for k in t["required"]:
        if data.get(k) in (None, ""):
            raise HTTPException(400, f"Поле '{t['labels'].get(k, k)}' обязательно")
    cols = list(data.keys())
    vals = [data[c] for c in cols]
    placeholders = ", ".join(["%s"] * len(cols))
    sql = (
        f"INSERT INTO {qi(t['table'])} ({qcols(cols)}) "
        f"VALUES ({placeholders}) RETURNING {qi(t['pk'])}"
    )
    with get_conn() as conn:
        try:
            row = conn.execute(sql, vals).fetchone()
            log_action(conn, user["id"], "create", f"{entity}:{row[t['pk']]}")
            conn.commit()
        except Exception as e:
            conn.rollback()
            raise HTTPException(400, f"Ошибка сохранения: {db_error_message(e)}")
    return {"ok": True, "id": row[t["pk"]]}


@app.put("/api/entities/{entity}/{item_id}")
def update_entity(entity: str, item_id: int, payload: dict, user=Depends(current_user)):
    ensure_table_access(entity, user, write=True)
    t = TABLES[entity]
    data = {k: payload.get(k) for k in t["editable"]}
    for k in t["required"]:
        if data.get(k) in (None, ""):
            raise HTTPException(400, f"Поле '{t['labels'].get(k, k)}' обязательно")
    sets = ", ".join([f"{qi(c)} = %s" for c in data.keys()])
    vals = list(data.values()) + [item_id]
    sql = f"UPDATE {qi(t['table'])} SET {sets} WHERE {qi(t['pk'])} = %s"
    with get_conn() as conn:
        try:
            cur = conn.execute(sql, vals)
            if cur.rowcount == 0:
                raise HTTPException(404, "Запись не найдена")
            log_action(conn, user["id"], "update", f"{entity}:{item_id}")
            conn.commit()
        except HTTPException:
            raise
        except Exception as e:
            conn.rollback()
            raise HTTPException(400, f"Ошибка сохранения: {db_error_message(e)}")
    return {"ok": True}


@app.delete("/api/entities/{entity}/{item_id}")
def delete_entity(entity: str, item_id: int, user=Depends(current_user)):
    ensure_table_access(entity, user, write=True)
    t = TABLES[entity]
    with get_conn() as conn:
        try:
            cur = conn.execute(
                f"DELETE FROM {qi(t['table'])} WHERE {qi(t['pk'])} = %s",
                (item_id,),
            )
            if cur.rowcount == 0:
                raise HTTPException(404, "Запись не найдена")
            log_action(conn, user["id"], "delete", f"{entity}:{item_id}")
            conn.commit()
        except HTTPException:
            raise
        except Exception as e:
            conn.rollback()
            raise HTTPException(400, f"Ошибка удаления: {db_error_message(e)}")
    return {"ok": True}


# ---------------------------------------------------------------------------
# Журнал аудита (только администратор)
# ---------------------------------------------------------------------------
@app.get("/api/audit")
def audit_log_list(limit: int = 100, user=Depends(current_user)):
    if user["role"] != "admin":
        raise HTTPException(403, "Доступ только для администратора")
    limit = max(1, min(limit, 500))
    with get_conn() as conn:
        rows = conn.execute(
            'SELECT a.id, u.username, a.action, a.details, a.created_at '
            'FROM audit_log a LEFT JOIN app_user u ON u.id = a.user_id '
            'ORDER BY a.id DESC LIMIT %s',
            (limit,),
        ).fetchall()
    return {"items": [_row_to_jsonable(r) for r in rows]}


# ---------------------------------------------------------------------------
# Аналитика (дашборд): агрегаты для графиков
# ---------------------------------------------------------------------------
def _where(parts: list[str]) -> str:
    return (" WHERE " + " AND ".join(parts)) if parts else ""


@app.get("/api/analytics")
def analytics(
    city_id: int | None = None,
    vacancy_type_id: int | None = None,
    status: str = "",
    period: str = "all",
    user=Depends(current_user),
):
    period = period if period in ("all", "year", "12m") else "all"

    def period_clause(column: str) -> str | None:
        if period == "year":
            return f"EXTRACT(YEAR FROM {column}) = EXTRACT(YEAR FROM CURRENT_DATE)"
        if period == "12m":
            return f"{column} >= (CURRENT_DATE - INTERVAL '12 months')"
        return None

    cand_where: list[str] = []
    cand_params: list[Any] = []
    if city_id:
        cand_where.append('c."id_Город" = %s')
        cand_params.append(city_id)
    if status:
        cand_where.append('c."Статус" = %s')
        cand_params.append(status)
    cand_period = period_clause('c."Дата регистрации"')
    if cand_period:
        cand_where.append(cand_period)

    contract_where: list[str] = []
    contract_period = period_clause('d."дата назначения"')
    if contract_period:
        contract_where.append(contract_period)

    vac_where: list[str] = []
    vac_params: list[Any] = []
    if city_id:
        vac_where.append('e."id_Город" = %s')
        vac_params.append(city_id)
    if vacancy_type_id:
        vac_where.append('v."id_Тип_вакансии" = %s')
        vac_params.append(vacancy_type_id)

    emp_where: list[str] = []
    emp_params: list[Any] = []
    if city_id:
        emp_where.append('e."id_Город" = %s')
        emp_params.append(city_id)

    with get_conn() as conn:
        totals = {
            "candidates": conn.execute(
                f'SELECT COUNT(*) AS n FROM "Кандидат" c{_where(cand_where)}',
                cand_params,
            ).fetchone()["n"],
            "employers": conn.execute(
                f'SELECT COUNT(*) AS n FROM "Работодатель" e{_where(emp_where)}',
                emp_params,
            ).fetchone()["n"],
            "vacancies": conn.execute(
                f'SELECT COUNT(*) AS n FROM "Вакансии" v '
                f'JOIN "Работодатель" e ON e.id = v."id_Работодатель"{_where(vac_where)}',
                vac_params,
            ).fetchone()["n"],
            "contracts": conn.execute(
                f'SELECT COUNT(*) AS n FROM "Договор" d{_where(contract_where)}',
                [],
            ).fetchone()["n"],
        }

        vacancies_by_type = conn.execute(
            f'SELECT t."Наименование типа" AS label, COUNT(*)::int AS value '
            f'FROM "Вакансии" v '
            f'JOIN "Тип вакансии" t ON t.id = v."id_Тип_вакансии" '
            f'JOIN "Работодатель" e ON e.id = v."id_Работодатель"'
            f'{_where(vac_where)} '
            f'GROUP BY t."Наименование типа" ORDER BY value DESC',
            vac_params,
        ).fetchall()

        salary_by_type = conn.execute(
            f'SELECT t."Наименование типа" AS label, '
            f'ROUND(AVG(v."Уровень зарплаты"), 2)::float8 AS value '
            f'FROM "Вакансии" v '
            f'JOIN "Тип вакансии" t ON t.id = v."id_Тип_вакансии" '
            f'JOIN "Работодатель" e ON e.id = v."id_Работодатель"'
            f'{_where(vac_where)} '
            f'GROUP BY t."Наименование типа" ORDER BY value DESC',
            vac_params,
        ).fetchall()

        candidates_by_status = conn.execute(
            f'SELECT c."Статус" AS label, COUNT(*)::int AS value '
            f'FROM "Кандидат" c{_where(cand_where)} '
            f'GROUP BY c."Статус" ORDER BY value DESC',
            cand_params,
        ).fetchall()

        employers_by_city = conn.execute(
            f'SELECT g."Название города" AS label, COUNT(*)::int AS value '
            f'FROM "Работодатель" e '
            f'JOIN "Город" g ON g.id = e."id_Город"'
            f'{_where(emp_where)} '
            f'GROUP BY g."Название города" ORDER BY value DESC',
            emp_params,
        ).fetchall()

        candidates_by_month = conn.execute(
            f'SELECT to_char(date_trunc(\'month\', c."Дата регистрации"), \'YYYY-MM\') AS label, '
            f'COUNT(*)::int AS value '
            f'FROM "Кандидат" c{_where(cand_where)} '
            f'GROUP BY 1 ORDER BY 1',
            cand_params,
        ).fetchall()

    return {
        "totals": totals,
        "vacancies_by_type": [_row_to_jsonable(r) for r in vacancies_by_type],
        "salary_by_type": [_row_to_jsonable(r) for r in salary_by_type],
        "candidates_by_status": [_row_to_jsonable(r) for r in candidates_by_status],
        "employers_by_city": [_row_to_jsonable(r) for r in employers_by_city],
        "candidates_by_month": [_row_to_jsonable(r) for r in candidates_by_month],
    }


# ---------------------------------------------------------------------------
# Документы, ручной SQL и экспорт
# ---------------------------------------------------------------------------
@app.get("/api/docs/presets")
def docs_presets(user=Depends(current_user)):
    if not ROLE_ACCESS.get(user["role"], {}).get("docs"):
        raise HTTPException(403, "No access")
    return {"items": PRESET_DOCS}


def run_select_sql(sql: str, user: dict):
    clean = sql.strip().rstrip(";")
    low = clean.lower()
    if not (low.startswith("select") or low.startswith("with")):
        raise HTTPException(400, "Разрешены только SELECT/WITH запросы")
    forbidden = [
        "insert ", "update ", "delete ", "drop ", "alter ", "create ",
        "truncate ", "grant ", "revoke ", "comment ", "vacuum ",
    ]
    if any(f in low for f in forbidden):
        raise HTTPException(400, "Обнаружена запрещенная операция")
    if ";" in clean:
        raise HTTPException(400, "Разрешён только один SQL-запрос без точки с запятой")
    with get_conn() as conn:
        # Дополнительный уровень защиты: даже если лексическая проверка
        # что-то пропустит, PostgreSQL не даст изменить данные.
        try:
            conn.execute("SET TRANSACTION READ ONLY")
            rows = conn.execute(clean).fetchall()
            conn.rollback()
        except Exception as e:
            conn.rollback()
            raise HTTPException(400, f"Ошибка выполнения запроса: {db_error_message(e)}")
        log_action(conn, user["id"], "sql_query", clean[:500])
        conn.commit()
    data = [_row_to_jsonable(r) for r in rows]
    cols = list(data[0].keys()) if data else []
    return {"columns": cols, "rows": data}


@app.post("/api/docs/run")
def docs_run(req: SQLRequest, user=Depends(current_user)):
    if not ROLE_ACCESS.get(user["role"], {}).get("docs"):
        raise HTTPException(403, "No access")
    return run_select_sql(req.sql, user)


@app.post("/api/docs/export")
def docs_export(req: SQLRequest, user=Depends(current_user)):
    if not ROLE_ACCESS.get(user["role"], {}).get("docs"):
        raise HTTPException(403, "No access")
    result = run_select_sql(req.sql, user)
    output = io.StringIO()
    writer = csv.writer(output)
    writer.writerow(result["columns"])
    for r in result["rows"]:
        writer.writerow([r.get(c, "") for c in result["columns"]])
    output.seek(0)
    return StreamingResponse(
        iter([output.getvalue()]),
        media_type="text/csv",
        headers={"Content-Disposition": "attachment; filename=report.csv"},
    )
