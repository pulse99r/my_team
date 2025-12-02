const db = require('../db/dbConfig')

const getAllFollowers = async () => {
  // selects all followers 
  // get users/:id/followers
  try {
    const followers = await db.any('SELECT u.id, u.username, u.first_name, u.last_name FROM mt_followers f JOIN mt_users u ON u.id = f.follower_id WHERE f.user_id = $1;')
    return followers
  } catch (error) {
    return 'no friends found'
  }
};

const getAllFollowing = async (user_id, friend_id) => {
    // select all following 
    // Users/:id/following
  try {
    const following = await db.one('ISELECT u.id, u.username, u.first_name, u.last_name FROM mt_followers f JOIN mt_users u ON u.id = f.user_id WHERE f.follower_id = $1;')
    return following
  } catch (error) {
    return 'unable to insert record...'
  }
};

const createFollowers = async (user_id, follower_id) => {
    // Create Followers
    // users:/id/follow/:target_id
  
  try {
    const followers = await db.one('INSERT INTO mt_followers (user_id, follower_id) VALUES ($2, $1) RETURNING *;')
    return followers
  } catch (error) {
    return 'unable to insert record...'
  }
};

const deleteFollowers = async (follower_id,user_id) => {

  try {
    const followers = await db.one('DELETE FROM mt_followers WHERE user_id = $2 AND follower_id = $1;')
    return followers
  } catch (error) {
    return 'unable to delete record...'
  }
};


module.exports={
  getAllFollowers,
  getAllFollowing,
  createFollowers,
  deleteFollowers
};