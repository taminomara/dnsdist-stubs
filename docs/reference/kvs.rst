Key Value Store functions and objects
=====================================

These are all the functions, objects and methods related to the CDB and LMDB key value stores.

A lookup into a key value store can be done via the :func:`KeyValueStoreLookupRule` rule or
the :func:`KeyValueStoreLookupAction` action, using the usual selectors to match the incoming
queries for which the lookup should be done.

The first step is to get a :class:`KeyValueStore` object via one of the following functions:

* :func:`newCDBKVStore` for a CDB database ;
* :func:`newLMDBKVStore` for a LMDB one.
* :func:`newMMDBKVStore` for a MMDB one.

Then the key used for the lookup can be selected via one of the following functions:

* the exact qname with :func:`KeyValueLookupKeyQName` ;
* a suffix match via :func:`KeyValueLookupKeySuffix`, meaning that several lookups will be done, removing one label from the qname at a time, until a match has been found or there is no label left ;
* the source IP, in network byte order, with :func:`KeyValueLookupKeySourceIP` ;
* the value of an existing tag with :func:`KeyValueLookupKeyTag`.

For example, to do a suffix-based lookup into a LMDB KVS database, the following rule can be used:

.. code-block:: lua

  > kvs = newLMDBKVStore('/path/to/lmdb/database', 'database name')
  > addAction(AllRule(), KeyValueStoreLookupAction(kvs, KeyValueLookupKeySuffix(), 'kvs-suffix-result'))

For a query whose qname is "sub.domain.powerdns.com.", and for which only the "\\8powerdns\\3com\\0" key exists in the database,
this would result in the following lookups:

* ``\\3sub\\6domain\\8powerdns\\3com\\0``
* ``\\6domain\\8powerdns\\3com\\0``
* ``\\8powerdns\\3com\\0``

Then a match is found for the last key, and the corresponding value is stored into the 'kvs-suffix-result' tag. This tag can now be used in subsequent rules to take an action based on the result of the lookup.
Note that the tag is also created when the key has not been found, but the content of the tag is empty.

.. code-block:: lua

 > addAction(TagRule('kvs-suffix-result', 'this is the value obtained from the lookup'), SpoofAction('2001:db8::1'))

If the value found in the LMDB database for the key '\\8powerdns\\3com\\0' was 'this is the value obtained from the lookup', then the query is immediately answered with a AAAA record.


.. autoclass:: KeyValueStore

.. autofunction:: KeyValueLookupKeyQName

.. autofunction:: KeyValueLookupKeySourceIP

.. autofunction:: KeyValueLookupKeySuffix

.. autofunction:: KeyValueLookupKeyTag

.. autofunction:: newCDBKVStore

.. autofunction:: newLMDBKVStore

.. autofunction:: newMMDBKVStore
