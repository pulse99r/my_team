const db = require('../db/dbConfig')

const getAllposts = async () => {
  // selects all posts 
  // get /posts
  try {
    const posts = await db.any('SELECT p.id, p.created_by, u.username, p.heading, p.content, edited_at FROM mt_posts p LEFT JOIN mt_users u ON u.id = p.created_by ORDER BY p.date_created DESC;')
    return posts
  } catch (error) {
    return 'no friends found'
  }
};

const getOnePost = async (id) => {
  // Selects a sungle post 
  // get /posts/:id
  try {
    const post = await db.any('SELECT p.id, p.created_by, u.username, p.heading, p.content, p.response_to_mssg, p.date_created, p.edited_at FROM mt_posts p LEFT JOIN mt_users u ON u.id = p.created_by WHERE p.id = $1',[id])
    return post
  } catch (error) {
    return 'no user found'
  }
};
const getUserPost = async (id) => {
  // Selects a sungle post 
  // get /posts/:id
  try {
    const post = await db.any('SELECT * FROM mt_posts WHERE created_by = $1 ORDER BY date_created DESC')
    return post
  } catch (error) {
    return 'no user found'
  }
};

const createPost = async (body) => {
    // Create Followers
    // users:/id/follow/:target_id
    const {created_by, heading, content} = body;
  
  try {
    const posts = await db.one('INSERT INTO mt_posts (created_by, heading, content) VALUES ($1, $2, $3) RETURNING *')
    return posts
  } catch (error) {
    return 'unable to insert record...'
  }
};

const getAllReplies = async (id) => {
    // selects all replies to a post 
    // get /posts/:id/replies
    try {
        const replies = await db.any('SELECT r.id, r.created_by, u.username, r.content, r.date_created, r.edited_at FROM mt_posts r JOIN mt_users u ON u.id = r.created_by WHERE r.response_to_mssg = $1 ORDER BY r.date_created ASC',[id])
        return replies
    } catch (error) {
        return 'no friends found'
    }
};

const createReply = async (body) => {
    // Create replies
    // post/:id/replies
    const {created_by, heading, content} = body;
  
  try {
    const posts = await db.one('IINSERT INTO mt_posts (created_by, heading, content, response_to_mssg) VALUES ($1, 'RE:', $2, $3) RETURNING *;')
    return posts
  } catch (error) {
    return 'unable to insert record...'
  }
};


module.exports={
  getAllposts,
  getOnePost,
  getUserPost,
  createPost,
  getAllReplies,
  createReply
};