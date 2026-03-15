const client=require("twilio")(SID,TOKEN)

client.messages.create({

from:"whatsapp:+14155238886",
to:"whatsapp:+91XXXXXXXXXX",
body:"Your ticket numbers: 00001,00002"

})