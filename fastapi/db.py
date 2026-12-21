import os
import hashlib
import asyncpg

PROTOCOL = "postgresql"
USERNAME = os.getenv("POSTGRES_USER", "admin")
PASSWORD = os.getenv("POSTGRES_PASSWORD", "12345")
HOST = None
if os.path.exists("/.dockerenv"):
    HOST = "postgresql_mony"
    PORT = 5432          # container-to-container: internal port
else:
    HOST = "localhost"
    PORT = 5009          # from the host machine: published port
DATABASE = "database"

POSTGRESQL_URI = f"{PROTOCOL}://{USERNAME}:{PASSWORD}@{HOST}:{PORT}/{DATABASE}"


# create a table
async def create_table():
    sql = """
    CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
        username VARCHAR(50) NOT NULL UNIQUE,
        password VARCHAR(64) NOT NULL
    )
    """
    conn = await asyncpg.connect(POSTGRESQL_URI)
    try:
        await conn.execute(sql)
    finally:
        await conn.close()


async def create_user(username, password):
    sql = """
    INSERT INTO users (username, password)
    VALUES ($1, $2)
    """
    conn = await asyncpg.connect(POSTGRESQL_URI)
    try:
        await conn.execute(sql, username, password)
    finally:
        await conn.close()


async def read_user():
    sql = """
    SELECT * FROM users
    """
    conn = await asyncpg.connect(POSTGRESQL_URI)
    try:
        result = await conn.fetch(sql)
        return [dict(row) for row in result]
    finally:
        await conn.close()


async def update_user(id, username, new_password):
    sql = """
    UPDATE users
    SET username = $1, password = $2
    WHERE id = $3
    """
    conn = await asyncpg.connect(POSTGRESQL_URI)
    try:
        await conn.execute(sql, username, new_password, id)
    finally:
        await conn.close()


async def delete_user(id):
    sql = """
    DELETE FROM users
    WHERE id = $1
    """
    conn = await asyncpg.connect(POSTGRESQL_URI)
    try:
        await conn.execute(sql, id)
    finally:
        await conn.close()

async def sign_up(username,password):
    result = None
    sql = """
    INSERT INTO users (username, password)
    VALUES ($1, $2)
    """
    conn = await asyncpg.connect(POSTGRESQL_URI)
    try:
        await conn.execute(sql, username, hashlib.sha256(password.encode()).hexdigest())
        result = True
    except Exception as e:
        print(e)
    finally:
        await conn.close()

    if result is not None:
        return True
    else:
        return False

async def sign_in(username,password):
    result = None

    sql = """
    SELECT * FROM users
    WHERE username = $1
    AND password = $2
    """
    conn = await asyncpg.connect(POSTGRESQL_URI)
    try:
        r = await conn.fetch(sql, username, hashlib.sha256(password.encode()).hexdigest())
        if r != []:
            result = True
    except Exception as e:
        print(e)
    finally:
        await conn.close()

    if result is not None:
        return True
    else:
        return False



if __name__ == "__main__":
    import asyncio
    asyncio.run(create_table())
    print("success")
