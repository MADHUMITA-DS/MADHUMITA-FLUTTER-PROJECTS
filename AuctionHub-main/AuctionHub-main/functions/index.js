const functions = require("firebase-functions");
const admin = require("firebase-admin");
const nodemailer = require("nodemailer");

admin.initializeApp();

const transporter = nodemailer.createTransport({
  service: "gmail",
  auth: {
    user: "saigundumogula5@gmail.com",
    pass: "wgwx nwxt flay eoai",
  },
});

exports.sendBidNotificationEmails = functions.firestore
    .document("mail_queue/{emailId}")
    .onCreate(async (snap) => {
      const emailData = snap.data();

      console.log("Processing email for:", emailData.auctionTitle);

      try {
        const sellerDoc = await admin.firestore()
            .collection("users")
            .doc(emailData.sellerId)
            .get();

        if (!sellerDoc.exists) {
          throw new Error("Seller not found");
        }

        const sellerData = sellerDoc.data();
        const sellerEmail = sellerData.email;
        const sellerName = sellerData.displayName ||
          sellerData.name ||
          "Seller";

        const appUrl = emailData.appUrl || "https://auction-app-f0a4f.web.app";

        await transporter.sendMail({
          from: "\"AuctionHub\" <saigundumogula5@gmail.com>",
          to: sellerEmail,
          subject: `New Bid on ${emailData.auctionTitle}`,
          html: `
          <!DOCTYPE html>
          <html>
          <head>
            <meta charset="utf-8">
            <title>New Bid Alert</title>
          </head>
          <body style="font-family: Arial, sans-serif; max-width: 600px; 
                       margin: 0 auto; padding: 20px;">
            <div style="background: #4CAF50; color: white; padding: 20px; 
                        text-align: center; border-radius: 10px 10px 0 0;">
              <h1 style="margin: 0;">New Bid Alert</h1>
            </div>
            <div style="background: #f9f9f9; padding: 30px; 
                        border-radius: 0 0 10px 10px;">
              <p style="font-size: 16px;">Hi <strong>${sellerName}</strong>,</p>
              <p><strong>${emailData.bidderName}</strong> just placed a bid on:</p>
              <h2 style="color: #333; margin: 20px 0;">
                ${emailData.auctionTitle}
              </h2>
              <div style="background: white; padding: 20px; 
                          border-left: 4px solid #4CAF50; margin: 20px 0;">
                <p style="margin: 0; color: #666;">New Bid Amount:</p>
                <p style="font-size: 36px; color: #4CAF50; 
                          font-weight: bold; margin: 10px 0;">
                  Rs ${emailData.bidAmount}
                </p>
              </div>
              <p style="text-align: center; margin-top: 30px;">
                <a href="${appUrl}/#/auction/${emailData.auctionId}"
                   style="background: #4CAF50; color: white; padding: 12px 30px; 
                          text-decoration: none; border-radius: 5px; 
                          display: inline-block;">
                  View Auction
                </a>
              </p>
            </div>
            <p style="text-align: center; color: #999; font-size: 12px; 
                      margin-top: 20px;">
              AuctionHub - Real-time Auction Platform
            </p>
          </body>
          </html>
        `,
        });

        console.log("Email sent to seller:", sellerEmail);

        if (emailData.previousBidders && emailData.previousBidders.length > 0) {
          const emailPromises = emailData.previousBidders.map(
              async (bidderId) => {
                try {
                  const bidderDoc = await admin.firestore()
                      .collection("users")
                      .doc(bidderId)
                      .get();

                  if (!bidderDoc.exists) return;

                  const bidderData = bidderDoc.data();
                  const bidderEmail = bidderData.email;
                  const bidderName = bidderData.displayName ||
                    bidderData.name ||
                    "Bidder";

                  await transporter.sendMail({
                    from: "\"AuctionHub\" <saigundumogula5@gmail.com>",
                    to: bidderEmail,
                    subject: `Outbid on ${emailData.auctionTitle}`,
                    html: `
                    <!DOCTYPE html>
                    <html>
                    <head>
                      <meta charset="utf-8">
                      <title>Outbid Notification</title>
                    </head>
                    <body style="font-family: Arial, sans-serif; 
                                 max-width: 600px; margin: 0 auto; padding: 20px;">
                      <div style="background: #FF9800; color: white; 
                                  padding: 20px; text-align: center; 
                                  border-radius: 10px 10px 0 0;">
                        <h1 style="margin: 0;">You have been outbid</h1>
                      </div>
                      <div style="background: #f9f9f9; padding: 30px; 
                                  border-radius: 0 0 10px 10px;">
                        <p style="font-size: 16px;">
                          Hi <strong>${bidderName}</strong>,
                        </p>
                        <p>Someone just placed a higher bid on:</p>
                        <h2 style="color: #333; margin: 20px 0;">
                          ${emailData.auctionTitle}
                        </h2>
                        <div style="background: white; padding: 20px; 
                                    border-left: 4px solid #FF9800; 
                                    margin: 20px 0;">
                          <p style="margin: 0; color: #666;">
                            New Highest Bid:
                          </p>
                          <p style="font-size: 36px; color: #FF9800; 
                                    font-weight: bold; margin: 10px 0;">
                            Rs ${emailData.bidAmount}
                          </p>
                        </div>
                        <p style="text-align: center; margin-top: 30px;">
                          <a href="${appUrl}/#/auction/${emailData.auctionId}"
                             style="background: #FF9800; color: white; 
                                    padding: 12px 30px; text-decoration: none; 
                                    border-radius: 5px; display: inline-block;">
                            Place a New Bid
                          </a>
                        </p>
                      </div>
                    </body>
                    </html>
                  `,
                  });

                  console.log("Outbid email sent to:", bidderEmail);
                } catch (bidderError) {
                  console.error("Error sending to bidder:", bidderError);
                }
              },
          );

          await Promise.all(emailPromises);
        }

        await snap.ref.update({
          status: "sent",
          sentAt: admin.firestore.FieldValue.serverTimestamp(),
        });

        console.log("All emails sent successfully");
      } catch (error) {
        console.error("Email error:", error);

        await snap.ref.update({
          status: "failed",
          error: error.message,
          failedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }
    });

exports.cleanupOldEmails = functions.pubsub
    .schedule("every 24 hours")
    .onRun(async () => {
      const cutoffDate = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);

      const oldEmails = await admin.firestore()
          .collection("mail_queue")
          .where("sentAt", "<", cutoffDate)
          .get();

      const batch = admin.firestore().batch();
      oldEmails.docs.forEach((doc) => batch.delete(doc.ref));

      await batch.commit();

      console.log(`Cleaned up ${oldEmails.size} old emails`);
    });
