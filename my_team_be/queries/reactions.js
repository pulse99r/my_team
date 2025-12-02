const db = require('../db/dbConfig')

const getAllReactions = async () => {
  // selects all users 
  // GET /posts/:id/reactions
  try {
    const reactions = await db.any('SELECT r.id, r.user_id, u.username, r.reaction, r.date_created FROM mt_post_reactions r JOIN mt_users u ON u.id = r.user_id WHERE r.post_id = $1;')
    return reactions
  } catch (error) {
    return 'no friends found'
  }
};

const createReaction = async (user_id, friend_id) => {

  try {
    const reaction = await db.one('INSERT INTO mt_post_reactions (post_id, user_id, reaction) VALUES ($1, $2, $3) ON CONFLICT (post_id, user_id) DO UPDATE SET reaction = EXCLUDED.reaction, date_created = now() RETURNING *;')
    return reaction
  } catch (error) {
    return 'unable to insert record...'
  }
};

const deleteReaction = async (user_id, friend_id) => {

  try {
    const deletedReaction = await db.one('DELETE FROM mt_post_reactions WHERE post_id = $1 AND user_id = $2;')
    return deletedReaction
  } catch (error) {
    return 'unable to delete record...'
  }
};


module.exports={
  getAllReactions,
  createReaction,
  deleteReaction
};