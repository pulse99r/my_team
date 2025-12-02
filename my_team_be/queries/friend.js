const db = require('../db/dbConfig')

const getAllFriends = async () => {
  // selects all users - get users/:id/friends
  try {
    const friends = await db.any('SELECT u.id, u.username, u.first_name, u.last_name FROM mt_friends f JOIN mt_users u ON (u.id = CASE WHEN f.user_id = $1 THEN f.friend_id ELSE f.user_id END) WHERE $1 IN (f.user_id, f.friend_id);')
    return friends
  } catch (error) {
    return 'no friends found'
  }
};

const createFriends = async (user_id, friend_id) => {

  console.log('query:',username, email, password_hash, first_name, last_name, phone, city, state_region, zip_code )
  try {
    const friends = await db.one('INSERT INTO mt_friends (user_id, friend_id) VALUES (LEAST($1, $2), GREATEST($1, $2)) RETURNING *;')
    return friends
  } catch (error) {
    return 'unable to insert record...'
  }
};

const deleteFriends = async (user_id, friend_id) => {

  try {
    const deletedFriend = await db.one('DELETE FROM mt_friend WHERE user_id = LEAST($1,$2) AND friend_id = GREATEST $1,$2);')
    return deletedFriend
  } catch (error) {
    return 'unable to delete record...'
  }
};


module.exports={
  getAllFriends,
  createFriends,
  deleteFriends
};