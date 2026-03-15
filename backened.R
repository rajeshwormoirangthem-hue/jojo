const express=require("express")
const Razorpay=require("razorpay")
const QRCode=require("qrcode")
const admin=require("firebase-admin")
const cors=require("cors")

const app=express()
app.use(express.json())
app.use(cors())
app.use(express.static("public"))

admin.initializeApp({
credential:admin.credential.applicationDefault()
})

const db=admin.firestore()

const razorpay=new Razorpay({
key_id:"RAZORPAY_KEY",
key_secret:"RAZORPAY_SECRET"
})

const MAX_TICKETS=10000

app.post("/create-order",async(req,res)=>{

let {qty}=req.body

let soldDoc=await db.collection("stats").doc("counter").get()

let sold=soldDoc.data().sold

if(sold+qty>MAX_TICKETS){
return res.json({error:"Sold Out"})
}

let order=await razorpay.orders.create({
amount:qty*100,
currency:"INR"
})

res.json(order)

})

app.post("/verify-payment",async(req,res)=>{

let {name,phone,qty,paymentId}=req.body

let counterRef=db.collection("stats").doc("counter")

let counter=await counterRef.get()

let sold=counter.data().sold

let serials=[]

for(let i=0;i<qty;i++){

sold++
serials.push(String(sold).padStart(5,"0"))

}

await counterRef.update({sold})

await db.collection("tickets").add({
name,
phone,
qty,
serials,
paymentId
})

let qr=await QRCode.toDataURL(serials.join(","))

res.json({serials,qr})

})

app.get("/sold",async(req,res)=>{

let doc=await db.collection("stats").doc("counter").get()

res.json(doc.data())

})

app.listen(3000,()=>{
console.log("Server running")
})