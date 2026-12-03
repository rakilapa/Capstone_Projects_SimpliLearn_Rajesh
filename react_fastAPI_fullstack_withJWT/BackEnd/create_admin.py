from getpass import getpass

from pydantic import ValidationError
from pwdlib import PasswordHash
from sqlalchemy.exc import IntegrityError

from database import Base, SessionLocal, engine
from models import User
from schemas import UserRegister


password_hash = PasswordHash.recommended()


def main():
	username = input("Admin username: ").strip()
	email = input("Admin email: ").strip()
	password = getpass("Admin password: ")
	password_confirmation = getpass("Confirm password: ")

	if password != password_confirmation:
		print("Passwords do not match.")
		return

	try:
		details = UserRegister(
			username=username,
			email=email,
			password=password,
		)
	except ValidationError as error:
		for issue in error.errors():
			field = ".".join(str(part) for part in issue["loc"])
			print(f"Invalid {field}: {issue['msg']}")
		return

	Base.metadata.create_all(bind=engine)
	db = SessionLocal()

	try:
		existing_user = db.query(User).filter(
			(User.username == details.username)
			| (User.email == details.email)
		).first()

		if existing_user:
			print("A user with that username or email already exists.")
			return

		admin = User(
			username=details.username,
			email=details.email,
			hashed_password=password_hash.hash(details.password),
			role="ADMIN",
		)
		db.add(admin)
		db.commit()
		print(f"Admin user '{admin.username}' created successfully.")
	except IntegrityError:
		db.rollback()
		print("A user with that username or email already exists.")
	finally:
		db.close()


if __name__ == "__main__":
	main()
