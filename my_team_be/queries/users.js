const db = require('../db/dbConfig')

const getAllUsers = async () => {
  // selects all users
  try {
    const users = await db.any('SELECT * FROM mt_users WHERE is_active = true ORDER BY id')
    return users
  } catch (error) {
    return 'no my_team users found'
  }
};

const getOneUser = async (id) => {
  // Selects a sungle user
  console.log('user id: ',id)
  try {
    const user = await db.one('SELECT * FROM mt_users WHERE id=$1',[id])
    
    return user

  } catch (error) {
    return 'valid it but no user found'
  }
};


const updateUser = async (body) => {
  const{
   username, email, first_name, last_name, phone, city, state_region, zip_code, is_active
  } = body;
  console.log('query:',username, email, first_name, last_name, phone, city, state_region, zip_code, is_active)
  try {
    const newUser = await db.one('UPDATE mt_users SET username = $2, email = $3, first_name = $4, last_name = $5, phone = $6, city = $7, state_region = $8, zip_code = $9, is_active = $10 WHERE id = $1 RETURNING *')
    return newUser
  } catch (error) {
    return 'no users found'
  }
};

const createUser = async (body) => {
  const{
   username, email, password_hash, first_name, last_name, phone, city, state_region, zip_code
  } = body;
  console.log('query:',username, email, password_hash, first_name, last_name, phone, city, state_region, zip_code )
  try {
    const newUser = await db.one('INSERT INTO mt_users (username, email, password_hash, first_name, last_name, phone, city, state_region, zip_code) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9) RETURNING id, username, email, date_created;')
    return newUser
  } catch (error) {
    return 'unable to insert record...'
  }
};

const deleteUser = async (id) => {
  console.log('query:',username, email, password_hash, first_name, last_name, phone, city, state_region, zip_code )
  try {
    const deletedUser = await db.one('DELETE * FROM mt_users WHERE id = $1;')
    return deletedUser
  } catch (error) {
    return 'unable to insert record...'
  }
};

module.exports={
  getAllUsers,
  getOneUser,
  updateUser,
  createUser,
  deleteUser
};