const http=require("http");
const fs=require("fs");
const path=require("path");
const root=__dirname;
const mime={".html":"text/html",".css":"text/css",".js":"application/javascript",".json":"application/json",".png":"image/png",".jpg":"image/jpeg",".jpeg":"image/jpeg",".svg":"image/svg+xml",".mp4":"video/mp4",".webp":"image/webp"};
http.createServer((req,res)=>{
 let pathname=decodeURIComponent(new URL(req.url,"http://localhost").pathname);
 let file=path.resolve(root,"."+pathname);
 if(!file.startsWith(root+path.sep)&&file!==root){res.writeHead(403);return res.end("Forbidden");}
 fs.stat(file,(err,stat)=>{
  if(err||!stat.isFile()){res.writeHead(404);return res.end("Not Found");}
  res.writeHead(200,{"Content-Type":mime[path.extname(file).toLowerCase()]||"application/octet-stream"});
  fs.createReadStream(file).pipe(res);
 });
}).listen(5500,"127.0.0.1",()=>console.log("KIDS FUN WORLD running at http://localhost:5500"));
