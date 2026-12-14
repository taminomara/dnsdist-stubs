--- @meta

--- Represents a Key Value Store
---
--- @class KeyValueStore
local KeyValueStore = {}

--- Does a lookup into the corresponding key value store, and return the result as a string.
--- The key can be a :class:`ComboAddress` obtained via the :func:`newCA`, a :class:`DNSName` obtained via the :func:`newDNSName` function, or a raw string.
---
--- @param key ComboAddress|DNSName|string The key to look up
--- @param wireFormat? boolean If the key is DNSName, whether to use to do the lookup in wire format (default) or in plain text
--- @return string
function KeyValueStore:lookup(key, wireFormat) end

--- Does a suffix-based lookup into the corresponding key value store, and return the result as a string.
--- The key should be a :class:`DNSName` object obtained via the :func:`newDNSName` function, and several lookups will be done, removing one label from the name at a time until a match has been found or there is no label left.
--- If ``minLabels`` is set to a value larger than 0 the lookup will only be done as long as there is at least ``minLabels`` remaining. For example if the initial domain is "sub.powerdns.com." and ``minLabels`` is set to 2, lookups will only be done for "sub.powerdns.com." and "powerdns.com.".
---
--- @param key DNSName The name to look up
--- @param minLabels? integer The minimum number of labels to do a lookup for. Default is 0 which means unlimited
--- @param wireFormat? boolean Whether to do the lookup in wire format (default) or in plain text
--- @return string
function KeyValueStore:lookupSuffix(key, minLabels, wireFormat) end

--- Reload the database if this is supported by the underlying store. As of 1.4.0, only CDB stores can be reloaded, and this method is a no-op for LMDB stores.
function KeyValueStore:reload() end

--- Return a new KeyValueLookupKey object that, when passed to :func:`KeyValueStoreLookupAction` or :func:`KeyValueStoreLookupRule`, will return the qname of the query in DNS wire format.
---
--- @param wireFormat? boolean Whether to do the lookup in wire format (default) or in plain text
--- @return KeyValueLookupKey
function KeyValueLookupKeyQName(wireFormat) end

--- Return a new KeyValueLookupKey object that, when passed to :func:`KeyValueStoreLookupAction` or :func:`KeyValueStoreLookupRule`, will return the source IP of the client in network byte-order.
---
--- @param v4mask? integer Mask applied to IPv4 addresses. Default is 32 (the whole address)
--- @param v6mask? integer Mask applied to IPv6 addresses. Default is 128 (the whole address)
--- @param includePort? boolean Whether to append the port (in network byte-order) after the address. Default is false. Note that this option is NOT compatible with MMDB databases.
--- @return KeyValueLookupKey
function KeyValueLookupKeySourceIP(v4mask, v6mask, includePort) end

--- Return a new KeyValueLookupKey object that, when passed to :func:`KeyValueStoreLookupAction` or :func:`KeyValueStoreLookupRule`, will return a vector of keys based on the labels of the qname in DNS wire format or plain text.
--- For example if the qname is sub.domain.powerdns.com. the following keys will be returned:
---
--- * ``\\3sub\\6domain\\8powerdns\\3com\\0``
--- * ``\\6domain\\8powerdns\\3com\\0``
--- * ``\\8powerdns\\3com\\0``
--- * ``\\3com\\0``
--- * ``\\0``
---
--- If ``minLabels`` is set to a value larger than 0 the lookup will only be done as long as there is at least ``minLabels`` remaining. Taking back our previous example, it means only the following keys will be returned if ``minLabels`` is set to 2;
---
--- * ``\\3sub\\6domain\\8powerdns\\3com\\0``
--- * ``\\6domain\\8powerdns\\3com\\0``
--- * ``\\8powerdns\\3com\\0``
---
--- @param minLabels? integer The minimum number of labels to do a lookup for. Default is 0 which means unlimited
--- @param wireFormat? boolean Whether to do the lookup in wire format (default) or in plain text
--- @return KeyValueLookupKey
function KeyValueLookupKeySuffix(minLabels, wireFormat) end

--- Return a new KeyValueLookupKey object that, when passed to :func:`KeyValueStoreLookupAction`, will return the value of the corresponding tag for this query, if it exists.
---
--- @param tagName string The name of the tag.
--- @return KeyValueLookupKey
function KeyValueLookupKeyTag(tagName) end

--- Return a new KeyValueStore object associated to the corresponding CDB database. The modification time
--- of the CDB file will be checked every 'refreshDelay' second and the database re-opened if needed.
---
--- @param filename string The path to an existing CDB database
--- @param refreshDelay integer The delay in seconds between two checks of the database modification time. 0 means disabled
--- @return KeyValueStore
function newCDBKVStore(filename, refreshDelay) end

--- Return a new KeyValueStore object associated to the corresponding LMDB database. The database must have been created
--- with the ``MDB_NOSUBDIR`` flag. Since 1.7.0, the database is opened with the ``MDB_READONLY`` flag, and optionally with ``MDB_NOLOCK`` if ``noLock`` is set to true.
---
--- @param filename string The path to an existing LMDB database created with ``MDB_NOSUBDIR``
--- @param dbName string The name of the database to use
--- @param noLock? boolean Whether to open the database with the ``MDB_NOLOCK`` flag. Default is false
--- @return KeyValueStore
function newLMDBKVStore(filename, dbName, noLock) end

--- .. versionadded:: 2.2.0
---
--- Return a new KeyValueStore object associated to the corresponding MMDB database. The database can be created using :func:`openMMDB`.
---
--- @param mmdb MMDB The reference to an existing MMDB database created with :func:`openMMDB`.
--- @param queryParams string|string[] Key or list of keys to fetch from the retrieved object from the MMDB database. Use empty list to retrieve the whole object.
--- @return KeyValueStore
function newMMDBKVStore(mmdb, queryParams) end
