const express = require('express')
const app = express()
// const messageController = require("./controllers/messages")
// const usersController = require('./controllers/users')

// const cors = require('cors')
app.use(express.json())

// app.use(cors())


// -------- project routes -------- 
// app.use('/messages', messageController)
// app.use('/users', usersController)

// -------- Default or Home routes -------- 
// app.get('cors', (req, res) => {
//   res.set('Access-Control-Allow-Origin', '*');
//   res.send({ "msg": "This has CORS enabled 🎈" })
// })

app.get('/', (req, res) => {
  const msg = `
  Welcome to my teams backend website!!
  `
  res.send(msg)
})

app.get('*path', (req, res) => {
  res.send('The page you are looking for does not exist')
})

module.exports = app;
