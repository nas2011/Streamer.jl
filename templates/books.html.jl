# @htl("""
#   <table>
#     <caption><h3>Selected Books</h3></caption>
#     <thead>
#       <tr>
#         <th>Book</th>
#         <th>Authors</th>
#       </tr>
#     </thead>
#     <tbody>
#       $([@htl("""
#           <tr>
#             <td>$(book.name) $(book.year)</td>
#             <td>$(join(book.authors, " & "))</td>
#           </tr>
#         """) for book in block.params["books"]])
#     </tbody>
#   </table>
# """)

render_row(book) = @htl("""
  <tr>
    <td>$(book.name) ($(book.year))</td>
    <td>$(join(book.authors, " & "))</td>
  </tr>
""")

books = block.params["books"]

@htl("""
  <table>
    <thead>
      <tr><th>Book</th><th>Authors</th></tr>
    </thead>
    <tbody>
      $((render_row(b) for b in books))
    </tbody>
  </table>
""")