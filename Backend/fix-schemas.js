const fs = require('fs');
const path = require('path');

const schemasDir = path.join(__dirname, 'src', 'schemas');
const files = fs.readdirSync(schemasDir);

files.forEach(file => {
  if (!file.endsWith('.ts')) return;
  const filePath = path.join(schemasDir, file);
  let content = fs.readFileSync(filePath, 'utf8');

  // Regex to match "export const XSchema = SchemaFactory.createForClass(X);"
  const regex = /export const (\w+Schema) = SchemaFactory\.createForClass\(\w+\);/g;
  
  if (regex.test(content) && !content.includes('.set(\'toJSON\'')) {
    content = content.replace(regex, (match, schemaName) => {
      return match + `
${schemaName}.set('toJSON', {
  virtuals: true,
  transform: (doc, ret) => {
    ret.id = ret._id;
    delete ret._id;
    delete ret.__v;
  }
});
${schemaName}.set('toObject', {
  virtuals: true,
  transform: (doc, ret) => {
    ret.id = ret._id;
    delete ret._id;
    delete ret.__v;
  }
});`;
    });
    fs.writeFileSync(filePath, content, 'utf8');
    console.log(`Updated ${file}`);
  }
});
